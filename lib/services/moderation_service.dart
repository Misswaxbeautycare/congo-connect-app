import '../main.dart';

class ModerationService {
  /// Types de contenu signalables: 'shop', 'property', 'review', 'user', 'message'.
  static Future<void> submitReport({
    required String itemType,
    required String itemId,
    required String reason,
    String? details,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    await supabase.from('reports').insert({
      'reporter_id': userId,
      'item_type': itemType,
      'item_id': itemId,
      'reason': reason,
      'details': details,
    });
  }

  static Future<void> blockUser(String blockedId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    await supabase.from('blocked_users').upsert({
      'blocker_id': userId,
      'blocked_id': blockedId,
    });
  }

  static Future<void> unblockUser(String blockedId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    await supabase
        .from('blocked_users')
        .delete()
        .eq('blocker_id', userId)
        .eq('blocked_id', blockedId);
  }

  /// Ids des utilisateurs que l'utilisateur connecté a bloqués.
  static Future<Set<String>> getBlockedIds() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return {};
    final response = await supabase
        .from('blocked_users')
        .select('blocked_id')
        .eq('blocker_id', userId);
    return (response as List).map((e) => e['blocked_id'] as String).toSet();
  }

  /// Vrai si [otherUserId] a bloqué l'utilisateur connecté.
  static Future<bool> isBlockedBy(String otherUserId) async {
    try {
      final result = await supabase.rpc('i_am_blocked_by', params: {'other': otherUserId});
      return result == true;
    } catch (_) {
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getAllReportsForAdmin() async {
    final response = await supabase
        .from('reports')
        .select()
        .order('created_at', ascending: false);
    return (response as List).cast<Map<String, dynamic>>();
  }

  static Future<void> setReportStatus(String reportId, String status) async {
    await supabase.from('reports').update({'status': status}).eq('id', reportId);
  }

  /// Supprime définitivement le compte de l'utilisateur connecté et ses données.
  static Future<void> deleteMyAccount() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid != null) {
      try {
        final files = await supabase.storage.from('documents-verification').list(path: uid);
        if (files.isNotEmpty) {
          await supabase.storage
              .from('documents-verification')
              .remove(files.map((f) => '$uid/${f.name}').toList());
        }
      } catch (_) {
        // On continue: la suppression du compte ne doit pas être bloquée par ça.
      }
    }
    await supabase.rpc('delete_my_account');
  }
}
