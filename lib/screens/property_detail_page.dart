import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/ad_contact.dart';
import '../models/property.dart';
import '../widgets/report_dialog.dart';

class PropertyDetailPage extends StatelessWidget {
  final Property property;

  const PropertyDetailPage({super.key, required this.property});

  String _priceLabel() {
    if (property.price == null) return '';
    final unit = switch (property.priceUnit) {
      'mois' => '/mois',
      'vente' => '',
      _ => '/nuit',
    };
    return '${property.price!.toStringAsFixed(0)} €$unit';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: property.photos.isNotEmpty
                  ? PageView(
                      children: property.photos
                          .map((url) => CachedNetworkImage(imageUrl: url, fit: BoxFit.cover))
                          .toList(),
                    )
                  : Container(color: const Color(0xFF102D55).withOpacity(0.15)),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.title,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (property.price != null)
                      Text(_priceLabel(),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF102D55))),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (property.propertyType != null)
                          _Tag(icon: Icons.home_outlined, text: property.propertyType!),
                        if (property.rooms != null)
                          _Tag(icon: Icons.bed_outlined, text: '${property.rooms} chambre(s)'),
                        _Tag(
                          icon: property.isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
                          text: property.isAvailable ? 'Disponible' : 'Indisponible',
                        ),
                      ],
                    ),
                    if (property.description != null && property.description!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(property.description!, style: const TextStyle(fontSize: 14, height: 1.4)),
                    ],
                    if (property.address != null && property.address!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18, color: Colors.black54),
                          const SizedBox(width: 6),
                          Expanded(child: Text(property.address!, style: const TextStyle(fontSize: 13))),
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => openAdChat(context, kind: 'property', adId: property.id, ownerId: property.ownerId, title: property.title),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: const Text('Envoyer un message'),
                          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => showReportDialog(context, itemType: 'property', itemId: property.id),
                        icon: const Icon(Icons.flag_outlined, size: 16, color: Colors.black45),
                        label: const Text('Signaler cette annonce',
                            style: TextStyle(color: Colors.black45, fontSize: 12.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12.5)),
      ],
    );
  }
}
