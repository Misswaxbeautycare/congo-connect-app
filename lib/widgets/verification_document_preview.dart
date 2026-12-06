import 'package:flutter/material.dart';
import '../services/image_upload_service.dart';

/// Aperçu du document de vérification d'une boutique (visible par l'admin).
/// Le document est dans un espace privé: on demande un lien temporaire.
class VerificationDocumentPreview extends StatelessWidget {
  final String stored;

  const VerificationDocumentPreview({super.key, required this.stored});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: ImageUploadService.resolveDocumentUrl(stored),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final url = snapshot.data;
        if (url == null) {
          return const Text(
            'Document de vérification indisponible',
            style: TextStyle(fontSize: 12.5, color: Colors.black45),
          );
        }
        return GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => Dialog(
              child: InteractiveViewer(child: Image.network(url)),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(url, width: 44, height: 44, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
              const Text(
                'Document de vérification (toucher pour agrandir)',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF102D55)),
              ),
            ],
          ),
        );
      },
    );
  }
}
