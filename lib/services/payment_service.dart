import 'package:url_launcher/url_launcher.dart';
import '../main.dart';

/// Lance le paiement Mobile Money (CinetPay) d'une commande via la fonction Supabase.
class PaymentService {
  /// Renvoie le montant et la devise payés, après ouverture de la page de paiement.
  static Future<({num amount, String currency})> pay(String orderId) async {
    final res = await supabase.functions.invoke('cinetpay-init', body: {'order_id': orderId});
    final data = res.data;
    final url = data is Map ? data['payment_url'] as String? : null;
    if (url == null) {
      throw Exception(data is Map && data['error'] == 'paiement_non_configure'
          ? 'Le paiement n\'est pas encore activé.'
          : 'Paiement impossible pour le moment.');
    }
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) throw Exception('Impossible d\'ouvrir la page de paiement.');
    return (amount: data['amount'] as num, currency: data['currency'] as String);
  }
}
