import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class StockOutScreen extends StatefulWidget {
  const StockOutScreen({super.key});

  @override
  State<StockOutScreen> createState() => _StockOutScreenState();
}

class _StockOutScreenState extends State<StockOutScreen> {
  List<Product> products = [];
  Product? selectedProduct;

  final TextEditingController quantityController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await DatabaseHelper.instance.getProducts();

    setState(() {
      products = data;
    });
  }

  Future<void> stockOut() async {
    if (selectedProduct == null) return;

    int removeQty = int.parse(quantityController.text);

    if (removeQty > selectedProduct!.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Not enough stock available!"),
        ),
      );
      return;
    }

    int newQuantity = selectedProduct!.quantity - removeQty;

    await DatabaseHelper.instance.updateQuantity(
      selectedProduct!.id!,
      newQuantity,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Stock updated successfully"),
      ),
    );
    await DatabaseHelper.instance.addHistory(
  "Stock Out",
  selectedProduct!.name,
  "Removed $removeQty item(s)",
);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Out"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<Product>(
              decoration: const InputDecoration(
                labelText: "Select Product",
                border: OutlineInputBorder(),
              ),
              items: products.map((product) {
                return DropdownMenuItem(
                  value: product,
                  child: Text(
                    "${product.name} (Available: ${product.quantity})",
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedProduct = value;
                });
              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity to Remove",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: stockOut,
                child: const Text(
                  "Stock Out",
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