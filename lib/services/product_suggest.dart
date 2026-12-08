import '../main.dart';

/// Catégories de produits + suggestion automatique à partir de la description,
/// et prix conseillé calculé uniquement sur de vrais produits de la plateforme.
class ProductSuggest {
  static const categories = <String>[
    'Mode & vêtements',
    'Beauté & soins',
    'Électronique',
    'Maison & décoration',
    'Alimentation',
    'Santé & bien-être',
    'Enfants & bébés',
    'Auto & transport',
    'Éducation & livres',
    'Autre',
  ];

  static const conditions = <String>['Neuf avec étiquette', 'Neuf', 'Très bon état', 'Bon état', 'Satisfaisant'];
  static const sizes = <String>['XS', 'S', 'M', 'L', 'XL', 'XXL', '3XL', 'Taille unique'];
  static const colors = <String>[
    'Noir', 'Blanc', 'Gris', 'Beige', 'Marron', 'Rouge', 'Rose', 'Orange',
    'Jaune', 'Vert', 'Bleu', 'Violet', 'Doré', 'Argenté', 'Multicolore',
  ];
  static const materials = <String>[
    'Coton', 'Wax / pagne', 'Soie', 'Lin', 'Laine', 'Polyester', 'Cuir', 'Jean',
    'Bois', 'Métal', 'Plastique', 'Verre', 'Autre',
  ];

  static const _keywords = <String, List<String>>{
    'Mode & vêtements': ['robe', 'pagne', 'wax', 'chemise', 'pantalon', 'jupe', 'abaya', 'costume', 'chaussure', 'sac', 'veste', 'tenue', 'boubou', 'vêtement', 'vetement', 'bijou', 'montre', 'sandale'],
    'Beauté & soins': ['crème', 'creme', 'perruque', 'tresse', 'maquillage', 'parfum', 'savon', 'huile', 'cheveux', 'lissage', 'cils', 'vernis', 'beurre de karité'],
    'Électronique': ['téléphone', 'telephone', 'iphone', 'samsung', 'ordinateur', 'laptop', 'écran', 'ecran', 'chargeur', 'écouteur', 'ecouteur', 'tv', 'télé', 'tablette', 'câble', 'batterie'],
    'Maison & décoration': ['canapé', 'canape', 'table', 'chaise', 'lit', 'matelas', 'décoration', 'decoration', 'rideau', 'tapis', 'casserole', 'cuisine', 'lampe', 'meuble'],
    'Alimentation': ['sauce', 'épice', 'epice', 'riz', 'farine', 'manioc', 'poisson', 'viande', 'gâteau', 'gateau', 'boisson', 'jus', 'repas', 'traiteur', 'pondu', 'fufu'],
    'Santé & bien-être': ['complément', 'complement', 'tisane', 'vitamine', 'massage', 'médicament', 'medicament', 'thé', 'miel'],
    'Enfants & bébés': ['bébé', 'bebe', 'enfant', 'jouet', 'poussette', 'biberon', 'couche', 'puériculture'],
    'Auto & transport': ['voiture', 'moto', 'pneu', 'vélo', 'velo', 'pièce auto', 'camion'],
    'Éducation & livres': ['livre', 'cahier', 'cours', 'formation', 'manuel', 'stylo'],
  };

  /// Propose une catégorie d'après le nom + la description (null si aucun indice).
  static String? categoryFor(String text) {
    final t = text.toLowerCase();
    String? best;
    var bestScore = 0;
    _keywords.forEach((cat, words) {
      var score = 0;
      for (final w in words) {
        if (t.contains(w)) score++;
      }
      if (score > bestScore) {
        bestScore = score;
        best = cat;
      }
    });
    return best;
  }

  /// Prix médian des produits de la même catégorie (au moins 3 produits), sinon null.
  static Future<({double median, int count})?> priceHint(String category) async {
    try {
      final r = await supabase
          .from('products')
          .select('price')
          .eq('category', category)
          .not('price', 'is', null)
          .limit(100);
      final prices = (r as List).map((e) => (e['price'] as num).toDouble()).where((p) => p > 0).toList()..sort();
      if (prices.length < 3) return null;
      final mid = prices.length ~/ 2;
      final median = prices.length.isOdd ? prices[mid] : (prices[mid - 1] + prices[mid]) / 2;
      return (median: median, count: prices.length);
    } catch (_) {
      return null;
    }
  }
}
