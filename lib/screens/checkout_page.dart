import 'package:flutter/material.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';

class CheckoutPage extends StatefulWidget {
  final Product product;
  final Shop shop;

  const CheckoutPage({super.key, required this.product, required this.shop});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _address = TextEditingController();
  final _phone = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_address.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Indique ton adresse de livraison et ton téléphone.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final orderId = await OrderService.createOrder(
        product: widget.product,
        shop: widget.shop,
        deliveryAddress: _address.text.trim(),
        buyerPhone: _phone.text.trim(),
      );
      if (!mounted) return;
      if (PaymentConfig.enabled) {
        try {
          final r = await PaymentService.pay(orderId);
          if (!mounted) return;
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Paiement en cours'),
              content: Text('Termine le paiement de ${r.amount} ${r.currency} dans la page Mobile Money. '
                  'Ta commande passera en « payée » automatiquement dès que le paiement est confirmé.'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('$e. Ta commande est enregistrée : tu peux payer plus tard depuis « Mes achats ».')));
        }
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Commande enregistrée'),
          content: Text(PaymentConfig.enabled
              ? 'Ta commande est enregistrée.'
              : 'Ta commande est enregistrée. Le paiement Mobile Money sera disponible très bientôt ; '
                  'le vendeur a été prévenu.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'.contains('produit_vendu') ? 'Désolé, ce produit vient d\'être vendu.' : 'Erreur : $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final item = p.price ?? 0;
    final fee = Fees.serviceFee(item);
    final total = item + fee + p.shippingFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Ta commande')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          Text('Vendu par ${widget.shop.name}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          _row('Commande', Fees.money(item)),
          _row('Frais de protection acheteur', Fees.money(fee)),
          _row('Livraison locale', p.shippingFee == 0 ? 'Gratuite' : Fees.money(p.shippingFee)),
          const Divider(height: 28),
          _row('Total à payer', Fees.money(total), bold: true),
          const SizedBox(height: 24),
          const Text('Livraison', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _address,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Adresse de livraison (quartier, ville)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Ton téléphone (jamais montré au vendeur)',
              helperText: 'Utilisé uniquement par la plateforme et le livreur.',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _loading ? null : _confirm,
              child: _loading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Commander · ${Fees.money(total)}'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 17 : 15);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
