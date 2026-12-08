import 'package:flutter/material.dart';

class LegalNoticePage extends StatelessWidget {
  const LegalNoticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mentions légales')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Mentions légales',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Éditeur de l\'application',
            body:
                'CONNECT N GO est édité par Miss Nyunge Digital Services, entreprise individuelle établie en Belgique.\nContact : contact@missnyungedigitalservices.com',
          ),
          _Section(
            title: 'Nature du service',
            body:
                'CONNECT N GO est une plateforme de mise en relation : elle permet à des vendeurs et prestataires de présenter leurs produits et services, et à des clients de les contacter ou de les acheter. L\'application n\'est pas vendeur des produits proposés par les boutiques et n\'est pas partie aux contrats conclus entre utilisateurs.',
          ),
          _Section(
            title: 'Hébergement et prestataires',
            body:
                'Les données (comptes, boutiques, annonces, messages, photos) sont hébergées par Supabase Inc. Les paiements, lorsqu\'ils sont activés, sont traités par des prestataires de paiement tiers agréés ; l\'application ne stocke aucune donnée bancaire.',
          ),
          _Section(
            title: 'Protection des données (RGPD)',
            body:
                'Conformément au RGPD, tu disposes d\'un droit d\'accès, de rectification, d\'effacement, de limitation, d\'opposition et de portabilité sur tes données. Pour les exercer, écris à l\'adresse de contact ci-dessus. Tu peux aussi introduire une réclamation auprès de l\'Autorité de protection des données (Belgique) : autoriteprotectiondonnees.be. Le détail figure dans la Politique de confidentialité.',
          ),
          _Section(
            title: 'Cookies et traceurs',
            body:
                'L\'application ne dépose aucun cookie publicitaire tiers. Seules les données strictement nécessaires au fonctionnement (connexion, préférences) sont conservées sur ton appareil.',
          ),
          _Section(
            title: 'Propriété intellectuelle',
            body:
                'Le nom CONNECT N GO, le logo et l\'interface de l\'application sont la propriété de leur éditeur. Les contenus publiés par les utilisateurs (photos, descriptions) restent la propriété de leurs auteurs, qui accordent à la plateforme le droit de les afficher dans l\'application.',
          ),
          _Section(
            title: 'Signaler un contenu',
            body:
                'Tu peux signaler une annonce, une boutique ou un utilisateur depuis l\'application. Tu peux aussi écrire à l\'adresse de contact : les contenus illicites sont examinés et retirés dans les meilleurs délais.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 13.5, height: 1.5)),
        ],
      ),
    );
  }
}
