import 'package:flutter/material.dart';

/// Arbre des catégories de produits (niveau 1 > niveau 2 > niveau 3).
class CatNode {
  final String name;
  final IconData icon;
  final List<CatNode> children;
  const CatNode(this.name, [this.children = const [], this.icon = Icons.label_outline]);
  bool get isLeaf => children.isEmpty;
}

List<CatNode> _l(List<String> names) => [for (final n in names) CatNode(n)];

final List<CatNode> productCategories = [
  CatNode('Femmes', [
    CatNode('Vêtements', _l(['Manteaux et vestes', 'Sweats et sweats à capuche', 'Blazers et tailleurs', 'Robes', 'Jupes', 'Hauts et t-shirts', 'Jeans', 'Pantalons et leggings', 'Shorts', 'Pagnes et tenues wax', 'Pyjamas et lingerie', 'Maillots de bain'])),
    CatNode('Chaussures', _l(['Baskets', 'Ballerines', 'Mocassins et chaussures bateau', 'Bottes', 'Mules et sabots', 'Espadrilles', 'Claquettes et tongs', 'Chaussures à talons', 'Chaussures à lacets', 'Babies et Mary-Jane', 'Sandales', 'Chaussons et pantoufles'])),
    CatNode('Sacs', _l(['Sacs à main', 'Sacs à dos', 'Pochettes', 'Sacs de voyage'])),
    CatNode('Accessoires', _l(['Bandanas et foulards pour cheveux', 'Ceintures', 'Gants', 'Accessoires pour cheveux', 'Chapeaux et casquettes', 'Bijoux', 'Porte-clés', 'Écharpes et châles', 'Lunettes de soleil', 'Parapluies'])),
  ], Icons.woman),
  CatNode('Hommes', [
    CatNode('Vêtements', _l(['Manteaux et vestes', 'Sweats et sweats à capuche', 'Costumes et blazers', 'Chemises', 'T-shirts et polos', 'Jeans', 'Pantalons', 'Shorts', 'Tenues wax', 'Sous-vêtements'])),
    CatNode('Chaussures', _l(['Baskets', 'Chaussures à lacets', 'Bottes', 'Sandales', 'Mocassins'])),
    CatNode('Accessoires', _l(['Ceintures', 'Chapeaux et casquettes', 'Montres', 'Lunettes de soleil', 'Cravates et nœuds papillon', 'Bijoux', 'Écharpes'])),
    CatNode('Sacs', _l(['Sacs à dos', 'Sacoches', 'Sacs de voyage'])),
  ], Icons.man),
  CatNode('Articles de créateurs', [
    CatNode('Articles de créateurs pour femmes', _l(['Sacs de créateurs', 'Chaussures de créateurs', 'Accessoires de créateurs', 'Vêtements de créateurs'])),
    CatNode('Articles de créateurs pour hommes', _l(['Chaussures de créateurs', 'Accessoires de créateurs', 'Vêtements de créateurs'])),
  ], Icons.diamond_outlined),
  CatNode('Enfants', [
    CatNode('Filles', _l(['Vêtements', 'Chaussures', 'Accessoires'])),
    CatNode('Garçons', _l(['Vêtements', 'Chaussures', 'Accessoires'])),
    CatNode('Bébés', _l(['Vêtements bébé', 'Chaussons et chaussures', 'Literie et couvertures'])),
    CatNode('Jouets', _l(['Peluches', 'Jeux éducatifs', 'Jeux de construction', 'Poupées et figurines', 'Jeux d\'extérieur'])),
    CatNode('Puériculture', _l(['Poussettes', 'Sièges auto', 'Biberons et repas', 'Lits et chaises hautes'])),
  ], Icons.child_care),
  CatNode('Maison', [
    CatNode('Décoration', _l(['Tableaux et cadres', 'Bougies et parfums d\'intérieur', 'Vases et objets déco', 'Tapis', 'Rideaux'])),
    CatNode('Meubles', _l(['Canapés et fauteuils', 'Tables et chaises', 'Lits et matelas', 'Rangements', 'Bureaux'])),
    CatNode('Cuisine et arts de la table', _l(['Casseroles et poêles', 'Vaisselle', 'Couverts', 'Ustensiles'])),
    CatNode('Linge de maison', _l(['Draps et housses', 'Serviettes', 'Couvertures et plaids'])),
    CatNode('Électroménager', _l(['Réfrigérateurs et congélateurs', 'Machines à laver', 'Mixeurs et robots', 'Ventilateurs et climatiseurs'])),
    CatNode('Éclairage', _l(['Lampes', 'Lampes solaires', 'Guirlandes'])),
    CatNode('Bricolage et jardin', _l(['Outils', 'Jardinage', 'Matériaux'])),
  ], Icons.chair_alt_outlined),
  CatNode('Électronique', [
    CatNode('Téléphones et accessoires', _l(['Smartphones', 'Coques et protections', 'Chargeurs et câbles', 'Écouteurs', 'Batteries externes'])),
    CatNode('Ordinateurs et tablettes', _l(['Ordinateurs portables', 'Ordinateurs de bureau', 'Tablettes', 'Écrans', 'Claviers et souris'])),
    CatNode('Consoles et jeux vidéo', _l(['Consoles', 'Jeux vidéo', 'Manettes'])),
    CatNode('Audio', _l(['Enceintes', 'Casques', 'Radios'])),
    CatNode('Photo et vidéo', _l(['Appareils photo', 'Caméras', 'Objectifs et accessoires'])),
    CatNode('Télévisions', _l(['Télévisions', 'Décodeurs et antennes', 'Vidéoprojecteurs'])),
    CatNode('Objets connectés', _l(['Montres connectées', 'Bracelets d\'activité'])),
  ], Icons.devices_other),
  CatNode('Beauté & soins', [
    CatNode('Maquillage', _l(['Visage', 'Yeux', 'Lèvres', 'Pinceaux et accessoires'])),
    CatNode('Soins du visage', _l(['Crèmes', 'Nettoyants', 'Masques'])),
    CatNode('Soins du corps', _l(['Crèmes corporelles', 'Huiles et beurres', 'Savons et gels douche'])),
    CatNode('Cheveux', _l(['Perruques et tissages', 'Produits capillaires', 'Accessoires cheveux'])),
    CatNode('Parfums', _l(['Parfums femmes', 'Parfums hommes'])),
    CatNode('Ongles et cils', _l(['Vernis et faux ongles', 'Faux cils'])),
  ], Icons.spa_outlined),
  CatNode('Alimentation', [
    CatNode('Épices et sauces', _l(['Épices', 'Sauces', 'Condiments'])),
    CatNode('Produits locaux', _l(['Farines et céréales', 'Légumes et fruits', 'Poissons et viandes'])),
    CatNode('Plats et pâtisseries', _l(['Plats préparés', 'Gâteaux et pâtisseries', 'Snacks'])),
    CatNode('Boissons', _l(['Jus et boissons', 'Thés et tisanes', 'Cafés'])),
  ], Icons.restaurant_outlined),
  CatNode('Livres et médias', [
    CatNode('Livres', _l(['Romans', 'Livres pour enfants', 'Bandes dessinées', 'Livres religieux', 'Développement personnel'])),
    CatNode('Manuels et formations', _l(['Manuels scolaires', 'Cours et formations', 'Fournitures'])),
    CatNode('Musique', _l(['CD et vinyles', 'Partitions'])),
    CatNode('Films et séries', _l(['DVD et Blu-ray'])),
    CatNode('Magazines et journaux'),
  ], Icons.menu_book_outlined),
  CatNode('Loisirs et collections', [
    CatNode('Jeux de société'),
    CatNode('Puzzles'),
    CatNode('Jeux de plateau et jeux miniatures'),
    CatNode('Souvenirs', _l(['Objets d\'art africain', 'Souvenirs de voyage'])),
    CatNode('Pièces de monnaie et billets'),
    CatNode('Timbres'),
    CatNode('Cartes postales'),
    CatNode('Instruments de musique et équipement', _l(['Guitares', 'Percussions et tam-tams', 'Claviers et pianos', 'Micros et sono'])),
    CatNode('Loisirs créatifs', _l(['Couture et tissus', 'Peinture et dessin', 'Perles et bijoux faits main'])),
    CatNode('Rangements pour objets de collection'),
    CatNode('Accessoires de jeux'),
  ], Icons.extension_outlined),
  CatNode('Sport', [
    CatNode('Cyclisme', _l(['Vélos', 'Casques et protections', 'Accessoires vélo'])),
    CatNode('Fitness, course à pied et yoga', _l(['Haltères et poids', 'Tapis de yoga', 'Vêtements de sport'])),
    CatNode('Sports de plein air', _l(['Camping', 'Randonnée', 'Pêche'])),
    CatNode('Sports nautiques', _l(['Natation', 'Plongée'])),
    CatNode('Sports d\'équipe', _l(['Football', 'Basketball', 'Volleyball', 'Handball'])),
    CatNode('Sports de raquette', _l(['Tennis', 'Tennis de table', 'Badminton'])),
    CatNode('Golf'),
    CatNode('Équitation'),
    CatNode('Skateboards et trottinettes'),
    CatNode('Boxe et arts martiaux'),
    CatNode('Sports et jeux de loisir'),
    CatNode('Sports d\'hiver'),
  ], Icons.sports_soccer_outlined),
  CatNode('Auto & transport', [
    CatNode('Voitures'),
    CatNode('Motos et scooters'),
    CatNode('Pièces auto', _l(['Pneus et jantes', 'Batteries', 'Accessoires intérieur'])),
    CatNode('Vélos et trottinettes'),
  ], Icons.directions_car_outlined),
  CatNode('Autre'),
];
