import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController productIdController;
  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController quantityController;
  late TextEditingController priceController;
  late TextEditingController barcodeController;

  @override
  void initState() {
    super.initState();

    productIdController =
        TextEditingController(text: widget.product.productId);

        barcodeController =
    TextEditingController(text: widget.product.barcode);

    nameController =
        TextEditingController(text: widget.product.name);

    categoryController =
        TextEditingController(text: widget.product.category);

    quantityController =
        TextEditingController(
          text: widget.product.quantity.toString(),
        );

    priceController =
        TextEditingController(
          text: widget.product.price.toString(),
        );
  }

  Future<void> updateProduct() async {
    Product updatedProduct = Product(
  id: widget.product.id,
  productId: productIdController.text,
  barcode: barcodeController.text,
  name: nameController.text,
  category: categoryController.text,
  quantity: int.parse(quantityController.text),
  price: double.parse(priceController.text),
);

    await DatabaseHelper.instance.updateProduct(updatedProduct);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Product"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [

            TextField(
              controller: productIdController,
              decoration: const InputDecoration(
                labelText: "Product ID",
              ),
            ),

            const SizedBox(height: 15),

TextField(
  controller: barcodeController,
  decoration: const InputDecoration(
    labelText: "Barcode",
  ),
),

            const SizedBox(height: 15),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Product Name",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: "Category",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price",
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: updateProduct,
              child: const Text("Update Product"),
            ),
          ],
        ),
      ),
    );
  }
}