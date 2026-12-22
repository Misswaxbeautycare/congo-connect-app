import '../main.dart';
import '../models/chat_conversation.dart';
import 'notification_service.dart';
import 'moderation_service.dart';
import 'message_guard.dart';

class ChatService {
  /// Récupère (ou crée) la conversation entre l'utilisateur connecté et
  /// une boutique donnée. Retourne l'id de la conversation.
  static Future<String> getOrCreateConversation(String shopId) async {
    final userId = supabase.auth.currentUser!.id;
    final existing = await supabase
        .from('conversations')
        .select('id')
        .eq('shop_id', shopId)
        .eq('client_id', userId)
        .maybeSingle();
    if (existing != null) return existing['id'] as String;

    final created = await supabase
        .from('conversations')
        .insert({'shop_id': shopId, 'client_id': userId})
        .select('id')
        .single();
    return created['id'] as String;
  }

  /// Conversation à propos d'une annonce (troc, don, immobilier) :
  /// [kind] = 'listing' ou 'property'.
  static Future<String> getOrCreateAdConversation({
    required String kind,
    required String adId,
    required String ownerId,
    required String title,
  }) async {
    final userId = supabase.auth.currentUser!.id;
    final col = kind == 'property' ? 'property_id' : 'listing_id';
    final existing = await supabase
        .from('conversations')
        .select('id')
        .eq(col, adId)
        .eq('client_id', userId)
        .maybeSingle();
    if (existing != null) return existing['id'] as String;
    final created = await supabase
        .from('conversations')
        .insert({col: adId, 'owner_id': ownerId, 'client_id': userId, 'title': title})
        .select('id')
        .single();
    return created['id'] as String;
  }

  /// Toutes les conversations de l'utilisateur connecté : celles où il est
  /// client, et celles de ses boutiques (où il est le commerçant).
  static Future<List<ChatConversation>> getMyConversations() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final myShops = await supabase.from('shops').select('id').eq('owner_id', userId);
    final myShopIds = (myShops as List).map((s) => s['id'] as String).toList();

    final orFilter = myShopIds.isEmpty
        ? 'client_id.eq.$userId,owner_id.eq.$userId'
        : 'client_id.eq.$userId,owner_id.eq.$userId,shop_id.in.(${myShopIds.join(",")})';

    final response = await supabase
        .from('conversations')
        .select('*, shops(name, cover_url, owner_id)')
        .or(orFilter)
        .order('last_message_at', ascending: false);

    final blocked = await ModerationService.getBlockedIds();
    return (response as List)
        .cast<Map<String, dynamic>>()
        .where((item) {
          final clientId = item['client_id'] as String?;
          final ownerId = ((item['shops'] as Map?)?['owner_id'] as String?) ?? (item['owner_id'] as String?);
          final otherId = userId == clientId ? ownerId : clientId;
          return otherId == null || !blocked.contains(otherId);
        })
        .map((item) => ChatConversation.fromMap(item))
        .toList();
  }

  /// Id de l'autre participant (le client si on est commerçant, et inversement).
  static Future<String?> getOtherParticipantId(String conversationId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final convo = await supabase
        .from('conversations')
        .select('client_id, owner_id, shops(owner_id)')
        .eq('id', conversationId)
        .maybeSingle();
    if (convo == null) return null;
    final clientId = convo['client_id'] as String?;
    final ownerId = ((convo['shops'] as Map?)?['owner_id'] as String?) ?? (convo['owner_id'] as String?);
    return userId == clientId ? ownerId : clientId;
  }

  static Future<List<ChatMessage>> getMessages(String conversationId) async {
    final response = await supabase
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);
    return (response as List).map((item) => ChatMessage.fromMap(item as Map<String, dynamic>)).toList();
  }

  /// [system] = message automatique de l'application (offres) : pas de filtre.
  static Future<void> sendMessage(String conversationId, String content, {bool system = false}) async {
    if (!system && MessageGuard.isBlocked(content)) throw BlockedMessageException();
    final userId = supabase.auth.currentUser!.id;
    try {
      await supabase.from('messages').insert({
        'conversation_id': conversationId,
        'sender_id': userId,
        'content': content,
      });
    } catch (e) {
      // Filet de sécurité côté serveur (même règle).
      if ('$e'.contains('hors_plateforme')) throw BlockedMessageException();
      rethrow;
    }
    await supabase.from('conversations').update({
      'last_message': content,
      'last_message_at': DateTime.now().toIso8601String(),
    }).eq('id', conversationId);
    await _notifyOther(conversationId, userId, content);
  }

  static Future<void> _notifyOther(String conversationId, String userId, String content) async {
    // Notifier l'autre participant de la conversation (client ou commerçant).
    try {
      final convo = await supabase
          .from('conversations')
          .select('client_id, shop_id, owner_id, title, shops(owner_id, name)')
          .eq('id', conversationId)
          .single();
      final clientId = convo['client_id'] as String?;
      final ownerId = ((convo['shops'] as Map?)?['owner_id'] as String?) ?? (convo['owner_id'] as String?);
      final shopName = ((convo['shops'] as Map?)?['name'] as String?) ?? (convo['title'] as String?) ?? 'la boutique';
      final recipientId = userId == clientId ? ownerId : clientId;
      if (recipientId != null && recipientId != userId && !await ModerationService.isBlockedBy(recipientId)) {
        await NotificationService.notifyUser(
          userId: recipientId,
          title: 'Nouveau message',
          body: userId == clientId
              ? 'Un client vous a écrit sur $shopName : "$content"'
              : '$shopName vous a répondu : "$content"',
        );
      }
    } catch (_) {
      // La notification est un bonus ; on n'interrompt jamais l'envoi du message pour ça.
    }
  }
}
