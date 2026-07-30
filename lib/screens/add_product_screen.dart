import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import 'barcode_scanner_screen.dart';
import '../widgets/barcode_card.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final productIdController = TextEditingController();
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();
  final barcodeController = TextEditingController();

  @override
  void dispose() {
    productIdController.dispose();
    barcodeController.dispose();
    nameController.dispose();
    categoryController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    generateCodes();
  }

  Future<void> generateCodes() async {
    final next = await DatabaseHelper.instance.getNextProductNumber();

    final number = next.toString().padLeft(6, '0');

    setState(() {
      productIdController.text = "PRD$number";
      barcodeController.text = "EXQ$number";
    });
  }

  Future<void> saveProduct() async {
    try {
      Product product = Product(
        productId: productIdController.text.trim(),
        barcode: barcodeController.text.trim(),
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        quantity: int.parse(quantityController.text),
        price: double.parse(priceController.text),
      );

      await DatabaseHelper.instance.insertProduct(product);
      await DatabaseHelper.instance.addHistory(
        "Added Product",
        product.name,
        "Added ${product.quantity} item(s)",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Product saved successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      productIdController.clear();
      nameController.clear();
      categoryController.clear();
      quantityController.clear();
      priceController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Widget buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        onChanged: (_) {
          setState(() {});
        },
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            buildTextField(productIdController, "Product ID"),

            Row(
              children: [
                Expanded(child: buildTextField(barcodeController, "Barcode")),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.qr_code_scanner, size: 32),
                  onPressed: () async {
                    final barcode = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BarcodeScannerScreen(),
                      ),
                    );

                    if (barcode != null) {
                      barcodeController.text = barcode;
                    }
                  },
                ),
              ],
            ),

            BarcodeCard(
              barcode: barcodeController.text,
              productName: nameController.text.isEmpty
                  ? "New Product"
                  : nameController.text,
            ),

            const SizedBox(height: 15),

            buildTextField(nameController, "Product Name"),
            buildTextField(categoryController, "Category"),
            buildTextField(
              quantityController,
              "Quantity",
              keyboard: TextInputType.number,
            ),
            buildTextField(
              priceController,
              "Price",
              keyboard: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: saveProduct,
                child: const Text(
                  "Save Product",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
