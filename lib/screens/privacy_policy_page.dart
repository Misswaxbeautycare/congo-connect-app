import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Politique de confidentialité')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Politique de confidentialité',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Qui est responsable de tes données ?',
            body:
                'L\'éditeur de CONNECT N GO (voir Mentions légales) est responsable du traitement de tes données personnelles.',
          ),
          _Section(
            title: 'Données collectées',
            body:
                'Compte : adresse email et mot de passe (chiffré). Boutique : nom, catégorie, description, téléphone, adresse et photos que tu choisis de publier. Achats et ventes : produit, montant, adresse et téléphone de livraison. Messages : contenu des échanges entre utilisateurs et offres de prix. Favoris, rendez-vous et signalements.',
          ),
          _Section(
            title: 'Pourquoi ces données ?',
            body:
                'Pour faire fonctionner l\'application : afficher les boutiques et produits, permettre les échanges, traiter les commandes et les livraisons, générer les étiquettes d\'envoi, prévenir les fraudes et faire respecter les règles de la communauté. Nous ne vendons aucune donnée à des tiers.',
          ),
          _Section(
            title: 'Messages et modération',
            body:
                'Pour ta sécurité, les messages sont contrôlés automatiquement : ceux qui contiennent un numéro de téléphone, un email, un lien ou une invitation à continuer sur un autre réseau sont refusés. En cas de signalement, l\'équipe peut consulter la conversation concernée afin de traiter le litige.',
          ),
          _Section(
            title: 'Qui voit quoi ?',
            body:
                'Le vendeur voit l\'adresse et le téléphone de livraison uniquement pour les commandes qu\'il doit expédier. Quand quelqu\'un met ton produit en favori, tu es prévenu sans connaître son identité. Les autres utilisateurs ne voient jamais ton email.',
          ),
          _Section(
            title: 'Hébergement et sous-traitants',
            body:
                'Les données sont hébergées par Supabase. Les photos sont stockées dans un espace accessible par lien direct. Les paiements sont traités par des prestataires tiers agréés qui reçoivent uniquement les informations nécessaires au paiement.',
          ),
          _Section(
            title: 'Durée de conservation',
            body:
                'Tes données sont conservées tant que ton compte est actif. Les données de commande peuvent être conservées plus longtemps lorsque la loi l\'exige (obligations comptables).',
          ),
          _Section(
            title: 'Localisation',
            body:
                'L\'application n\'accède pas à ta position GPS. Les adresses affichées sont celles que tu saisis.',
          ),
          _Section(
            title: 'Tes droits',
            body:
                'Accès, rectification, suppression de ton compte et de tes données, opposition, portabilité : écris à l\'adresse de contact. Tu peux aussi saisir l\'Autorité de protection des données (autoriteprotectiondonnees.be).',
          ),
          _Section(
            title: 'Âge minimum',
            body:
                'L\'application est réservée aux personnes de 18 ans et plus, ou aux mineurs agissant avec l\'accord de leur représentant légal.',
          ),
          _Section(
            title: 'Contact',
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
