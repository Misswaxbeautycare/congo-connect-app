import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show UserAttributes;
import '../main.dart';
import '../services/image_upload_service.dart';
import '../services/moderation_service.dart';
import 'login_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _newPasswordController = TextEditingController();
  String? _avatarUrl;
  bool _uploadingAvatar = false;
  bool _loading = true;
  bool _loadError = false;
  bool _savingName = false;
  bool _savingPassword = false;
  String? _passwordMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final response = await supabase
          .from('profiles')
          .select('display_name, avatar_url, city')
          .eq('id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 15));
      if (mounted) {
        setState(() {
          _nameController.text = response?['display_name'] as String? ?? '';
          _avatarUrl = response?['avatar_url'] as String?;
          _cityController.text = response?['city'] as String? ?? '';
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadError = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadAvatar() async {
    final file = await ImageUploadService.pickImage();
    if (file == null) return;
    setState(() => _uploadingAvatar = true);
    try {
      final url = await ImageUploadService.uploadImage(file, folder: 'avatars');
      if (url != null) {
        final userId = supabase.auth.currentUser!.id;
        await supabase.from('profiles').update({'avatar_url': url}).eq('id', userId);
        setState(() => _avatarUrl = url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Échec de l\'envoi de la photo')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _saveName() async {
    setState(() => _savingName = true);
    try {
      final userId = supabase.auth.currentUser!.id;
      await supabase.from('profiles').update({
        'display_name': _nameController.text.trim(),
        'city': _cityController.text.trim(),
      }).eq('id', userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nom mis à jour !')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _changePassword() async {
    final newPassword = _newPasswordController.text.trim();
    if (newPassword.length < 6) {
      setState(() => _passwordMessage = 'Le mot de passe doit contenir au moins 6 caractères.');
      return;
    }
    setState(() {
      _savingPassword = true;
      _passwordMessage = null;
    });
    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      _newPasswordController.clear();
      setState(() => _passwordMessage = 'Mot de passe modifié avec succès !');
    } catch (e) {
      setState(() => _passwordMessage = 'Erreur : impossible de modifier le mot de passe.');
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer mon compte ?'),
        content: const Text(
          'Cette action est définitive. Votre compte, vos boutiques, vos annonces, '
          'vos messages et vos avis seront supprimés. Elle ne peut pas être annulée.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer définitivement', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ModerationService.deleteMyAccount();
      await supabase.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de supprimer le compte pour le moment. Réessaie plus tard.')),
      );
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _uploadingAvatar ? null : _uploadAvatar,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                          child: _avatarUrl == null
                              ? const Icon(Icons.person, size: 48, color: Colors.black38)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF0057B8),
                              shape: BoxShape.circle,
                            ),
                            child: _uploadingAvatar
                                ? const SizedBox(
                                    width: 14, height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(email, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                ),
                if (_loadError) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Impossible de charger ton profil pour le moment. '
                    'Tu peux quand même changer ton mot de passe ou te déconnecter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red, fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 32),
                const Text('Nom affiché', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(hintText: 'Ton nom'),
                ),
                const SizedBox(height: 16),
                const Text('Ma ville', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _cityController,
                  decoration: const InputDecoration(hintText: 'Ex : Lubumbashi, Kinshasa, Goma...'),
                ),
                const SizedBox(height: 12),
                _savingName
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _saveName,
                          child: const Text('Enregistrer'),
                        ),
                      ),
                const Divider(height: 48),
                const Text('Changer le mot de passe', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: 'Nouveau mot de passe (6 caractères min.)'),
                ),
                if (_passwordMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_passwordMessage!, style: TextStyle(
                    color: _passwordMessage!.startsWith('Erreur') || _passwordMessage!.startsWith('Le mot')
                        ? Colors.red : const Color(0xFF2E8B57),
                    fontSize: 13,
                  )),
                ],
                const SizedBox(height: 12),
                _savingPassword
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _changePassword,
                          child: const Text('Modifier le mot de passe'),
                        ),
                      ),
                const Divider(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _deleteAccount,
                    child: const Text('Supprimer mon compte',
                        style: TextStyle(color: Colors.black45, fontSize: 13)),
                  ),
                ),
              ],
            ),
    );
  }
}
