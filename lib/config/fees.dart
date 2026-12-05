/// Frais de service Congo Connect (ta marge), ajoutés au prix affiché à l'acheteur,
/// comme "Frais Vinted inclus". Le vendeur ajoute ses produits gratuitement.
class Fees {
  /// Pourcentage sur le prix du produit (0.05 = 5 %)
  static const double servicePercent = 0.05;

  /// Montant fixe ajouté en plus (même devise que les prix)
  static const double serviceFixed = 0.50;

  /// Frais de livraison locale proposés par défaut
  static const double defaultShipping = 0;

  static double serviceFee(double itemPrice) =>
      double.parse((itemPrice * servicePercent + serviceFixed).toStringAsFixed(2));

  /// Prix affiché à l'acheteur : produit + frais de service (sans livraison)
  static double buyerPrice(double itemPrice) =>
      double.parse((itemPrice + serviceFee(itemPrice)).toStringAsFixed(2));

  static String money(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';
}

/// Passe à true quand le paiement Mobile Money (CinetPay) est branché.
class PaymentConfig {
  static const bool enabled = false;
}
