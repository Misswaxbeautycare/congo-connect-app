import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';

/// Service partagé pour choisir une photo depuis la galerie/caméra et
/// l'envoyer sur le bucket Supabase Storage "listings". Utilisé pour les
/// boutiques, les dons et les annonces de troc/vente, afin que toutes les
/// images de l'application soient stockées et affichées de la même façon.
class ImageUploadService {
  static const String bucket = 'listings';
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickImage({bool fromCamera = false}) async {
    return _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
  }

  static Future<String?> uploadImage(XFile file, {required String folder}) async {
    final bytes = await file.readAsBytes();
    final ext = file.path.split('.').last.toLowerCase();
    final fileName = '$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await supabase.storage.from(bucket).uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/$ext',
            upsert: false,
          ),
        );

    return supabase.storage.from(bucket).getPublicUrl(fileName);
  }

  // ----- Documents de vérification: bucket PRIVÉ (jamais d'URL publique) -----
  static const String documentsBucket = 'documents-verification';

  /// Envoie un document dans le bucket privé, dans le dossier de l'utilisateur.
  /// Retourne le CHEMIN de stockage (pas une URL publique).
  static Future<String?> uploadPrivateDocument(XFile file) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final bytes = await file.readAsBytes();
    final ext = file.path.split('.').last.toLowerCase();
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await supabase.storage.from(documentsBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: 'image/$ext', upsert: false),
        );
    return path;
  }

  /// Transforme la valeur enregistrée en URL affichable (temporaire si privé).
  /// Les anciennes valeurs (URL http) sont renvoyées telles quelles.
  static Future<String?> resolveDocumentUrl(String? stored) async {
    if (stored == null || stored.isEmpty) return null;
    if (stored.startsWith('http')) return stored;
    try {
      return await supabase.storage.from(documentsBucket).createSignedUrl(stored, 300);
    } catch (_) {
      return null;
    }
  }
}
