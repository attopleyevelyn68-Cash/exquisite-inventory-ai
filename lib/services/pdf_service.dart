import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../database/database_helper.dart';
import '../models/product.dart';

class PdfService {
  static Future<void> generateReport({
    required int totalProducts,
    required int totalStock,
    required double inventoryValue,
    required int lowStock,
  }) async {
    final pdf = pw.Document();

    final List<Product> products =
    await DatabaseHelper.instance.getProducts();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    "Exquisite Inventory AI",
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.SizedBox(height: 8),

                pw.Center(
                  child: pw.Text(
                    "Inventory Report",
                    style: const pw.TextStyle(fontSize: 18),
                  ),
                ),

                pw.Divider(),

                pw.SizedBox(height: 20),

                
                pw.SizedBox(height: 30),

                pw.Divider(),

                pw.Text(
                  "Generated on: ${DateTime.now()}",
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}