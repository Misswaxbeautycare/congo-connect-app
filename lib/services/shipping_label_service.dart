import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'order_service.dart';

/// Génère une étiquette d'envoi (PDF 10 x 15 cm) pour une commande :
/// expéditeur (boutique), destinataire (client), produit et référence.
class ShippingLabelService {
  static String reference(OrderItem o) =>
      'CNG-${o.id.replaceAll('-', '').substring(0, 8).toUpperCase()}';

  static Future<void> printLabel(BuildContext context, OrderItem o) async {
    try {
      final doc = pw.Document();
      final ref = reference(o);
      final date = o.createdAt != null
          ? '${o.createdAt!.day.toString().padLeft(2, '0')}/${o.createdAt!.month.toString().padLeft(2, '0')}/${o.createdAt!.year}'
          : '';
      pw.Widget box(String title, List<String> lines) => pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            margin: const pw.EdgeInsets.only(bottom: 8),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1.2)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(title, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                for (final l in lines.where((e) => e.trim().isNotEmpty))
                  pw.Text(l, style: const pw.TextStyle(fontSize: 12)),
              ],
            ),
          );

      doc.addPage(
        pw.Page(
          pageFormat: const PdfPageFormat(100 * PdfPageFormat.mm, 150 * PdfPageFormat.mm, marginAll: 8 * PdfPageFormat.mm),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('CONNECT N GO', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text(ref, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 8),
              box('EXPEDITEUR', [o.shopName ?? '', o.shopAddress ?? '', o.shopPhone != null ? 'Tel : ${o.shopPhone}' : '']),
              box('DESTINATAIRE', [o.deliveryAddress ?? 'Adresse non renseignee', o.buyerPhone != null ? 'Tel : ${o.buyerPhone}' : '']),
              box('CONTENU', [o.productName, 'Commande du $date']),
              pw.Spacer(),
              pw.Center(
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: ref,
                  width: 60,
                  height: 60,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text('Fragile - Manipuler avec soin', style: const pw.TextStyle(fontSize: 9))),
            ],
          ),
        ),
      );
      await Printing.layoutPdf(name: 'Etiquette-$ref', onLayout: (_) async => doc.save());
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Étiquette impossible : $e')));
      }
    }
  }
}
