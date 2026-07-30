import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

class BarcodeCard extends StatelessWidget {
  final String barcode;
  final String productName;

  const BarcodeCard({
    super.key,
    required this.barcode,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              productName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 15),

            BarcodeWidget(
              barcode: Barcode.code128(),
              data: barcode,
              width: 250,
              height: 80,
              drawText: true,
            ),
          ],
        ),
      ),
    );
  }
}