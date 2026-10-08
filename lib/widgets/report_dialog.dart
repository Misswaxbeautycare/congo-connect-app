import 'package:flutter/material.dart';
import '../main.dart';
import '../services/moderation_service.dart';
import '../screens/login_page.dart';

const _reasons = <String, String>{
  'inapproprie': 'Contenu inapproprié ou choquant',
  'arnaque': 'Arnaque ou fausse annonce',
  'spam': 'Spam ou publicité abusive',
  'illegal': 'Produit ou service illégal',
  'harcelement': 'Harcèlement ou insultes',
  'autre': 'Autre raison',
};

/// Ouvre la feuille de signalement pour un contenu donné.
Future<void> showReportDialog(
  BuildContext context, {
  required String itemType,
  required String itemId,
}) async {
  if (supabase.auth.currentUser == null) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
    return;
  }

  String selected = 'inapproprie';
  final detailsController = TextEditingController();

  final send = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Signaler ce contenu',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text(
                    'Notre équipe examinera votre signalement.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  ..._reasons.entries.map(
                    (e) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(e.value),
                      value: e.key,
                      groupValue: selected,
                      onChanged: (v) => setSheetState(() => selected = v!),
                    ),
                  ),
                  TextField(
                    controller: detailsController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Détails (optionnel)'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Envoyer le signalement'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );

  if (send == true) {
    try {
      await ModerationService.submitReport(
        itemType: itemType,
        itemId: itemId,
        reason: selected,
        details: detailsController.text.trim().isEmpty ? null : detailsController.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Merci, votre signalement a été envoyé.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'envoyer le signalement. Réessaie.')),
        );
      }
    }
  }
}
