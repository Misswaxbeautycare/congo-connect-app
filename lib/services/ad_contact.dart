import 'package:flutter/material.dart';
import '../main.dart';
import '../screens/chat_conversation_page.dart';
import '../screens/login_page.dart';
import 'chat_service.dart';

/// Ouvre une conversation dans l'application avec l'annonceur
/// (troc, don, immobilier) : le numéro n'est jamais montré.
Future<void> openAdChat(
  BuildContext context, {
  required String kind, // 'listing' ou 'property'
  required String adId,
  required String? ownerId,
  required String title,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  if (supabase.auth.currentUser == null) {
    navigator.push(MaterialPageRoute(builder: (_) => const LoginPage()));
    return;
  }
  if (ownerId == null) {
    messenger.showSnackBar(const SnackBar(content: Text('Cette annonce est trop ancienne pour la messagerie.')));
    return;
  }
  if (ownerId == supabase.auth.currentUser!.id) {
    messenger.showSnackBar(const SnackBar(content: Text('C\'est ton annonce.')));
    return;
  }
  try {
    final id = await ChatService.getOrCreateAdConversation(
        kind: kind, adId: adId, ownerId: ownerId, title: title);
    navigator.push(MaterialPageRoute(
        builder: (_) => ChatConversationPage(conversationId: id, title: title)));
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir la messagerie pour le moment.')));
  }
}
