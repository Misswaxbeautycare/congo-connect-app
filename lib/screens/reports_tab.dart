import 'package:flutter/material.dart';
import '../services/moderation_service.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = ModerationService.getAllReportsForAdmin();
  }

  void _reload() {
    setState(() => _future = ModerationService.getAllReportsForAdmin());
  }

  String _typeLabel(String? t) {
    switch (t) {
      case 'shop':
        return 'Boutique';
      case 'property':
        return 'Bien immobilier';
      case 'review':
        return 'Avis';
      case 'user':
        return 'Utilisateur';
      case 'message':
        return 'Message';
      default:
        return t ?? '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data ?? [];
        if (reports.isEmpty) {
          return const Center(
            child: Text('Aucun signalement.', style: TextStyle(color: Colors.black54)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reports.length,
          itemBuilder: (context, i) {
            final r = reports[i];
            final done = r['status'] == 'done';
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_typeLabel(r['item_type'] as String?)} signalé(e)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (done ? const Color(0xFF2E8B57) : Colors.orange).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            done ? 'Traité' : 'Nouveau',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: done ? const Color(0xFF2E8B57) : Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Motif : ${r['reason']}', style: const TextStyle(fontSize: 13)),
                    if ((r['details'] as String?)?.isNotEmpty == true)
                      Text('Détails : ${r['details']}',
                          style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 4),
                    Text('Identifiant du contenu : ${r['item_id']}',
                        style: const TextStyle(fontSize: 11.5, color: Colors.black45)),
                    if (!done) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: () async {
                            await ModerationService.setReportStatus(r['id'] as String, 'done');
                            _reload();
                          },
                          child: const Text('Marquer comme traité'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
