import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conditions d\'utilisation')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Conditions Générales d\'Utilisation',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _Section(
            title: '1. Objet',
            body:
                'CONNECT N GO est une plateforme mettant en relation des vendeurs, prestataires, particuliers et clients. L\'application n\'est pas partie aux transactions conclues entre utilisateurs.',
          ),
          _Section(
            title: '2. Compte',
            body:
                'Tu dois fournir des informations exactes et protéger ton mot de passe. Un compte est personnel. Les boutiques sont validées par l\'équipe avant d\'être visibles.',
          ),
          _Section(
            title: '3. Règles de la communauté',
            body:
                'Il est interdit de : publier des contenus illégaux, trompeurs ou contrefaits ; harceler ou insulter ; vendre des produits interdits ; usurper une identité ; pousser un utilisateur à quitter la plateforme (numéro, email, lien, réseaux sociaux) pour conclure une vente ou un paiement ; contourner les frais de service.',
          ),
          _Section(
            title: '4. Messages et offres',
            body:
                'Les échanges se font dans la messagerie de l\'application. Les messages contenant des coordonnées ou des invitations à échanger hors plateforme sont automatiquement refusés. L\'acheteur peut proposer un prix ; le vendeur accepte ou refuse. Une offre acceptée donne droit à l\'achat au prix convenu via l\'application.',
          ),
          _Section(
            title: '5. Achats et paiements',
            body:
                'Le prix payé par l\'acheteur comprend le prix du produit, les frais de livraison indiqués et des frais de service de la plateforme. Tout paiement ou échange effectué en dehors de l\'application n\'est pas protégé et CONNECT N GO n\'en est pas responsable : seules les ventes conclues et payées dans l\'application sont protégées. Les paiements en ligne ne sont proposés que lorsqu\'ils sont disponibles dans l\'application.',
          ),
          _Section(
            title: '6. Livraison',
            body:
                'Le vendeur prépare le colis avec l\'étiquette générée par l\'application et met à jour le statut de la commande. L\'acheteur confirme la réception.',
          ),
          _Section(
            title: '7. Signalement, suspension et exclusion',
            body:
                'Tout contenu ou utilisateur peut être signalé. L\'équipe peut retirer un contenu, suspendre ou exclure un compte qui ne respecte pas ces règles, notamment en cas de fraude, de non-respect des présentes conditions, de la politique de confidentialité ou des mentions légales, de harcèlement ou de tentative de contournement de la plateforme. Un vendeur exclu peut être banni définitivement, boutique et annonces retirées, et les sommes en attente peuvent être retenues le temps de l\'examen. Pour signaler un vendeur, utilise le bouton « Signaler » sur sa boutique ou sur le produit.',
          ),
          _Section(
            title: '8. Responsabilité',
            body:
                'Chaque utilisateur est responsable de ses annonces et de ses échanges. Pour les rencontres, privilégie un lieu public. La plateforme n\'est pas responsable des litiges entre utilisateurs, sans préjudice de ses obligations légales.',
          ),
          _Section(
            title: '9. Données personnelles',
            body:
                'Le traitement des données est décrit dans la Politique de confidentialité.',
          ),
          _Section(
            title: '10. Modification des conditions',
            body:
                'Ces conditions peuvent évoluer ; en cas de changement important, tu en seras informé dans l\'application. Le droit belge est applicable.',
          ),
          _Section(
            title: '11. Contact',
            body:
                'contact@missnyungedigitalservices.com',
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
