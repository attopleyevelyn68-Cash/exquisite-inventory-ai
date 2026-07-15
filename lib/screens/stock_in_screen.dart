import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class StockInScreen extends StatefulWidget {
  const StockInScreen({super.key});

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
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

  Future<void> stockIn() async {
    if (selectedProduct == null) return;

    int addQty = int.parse(quantityController.text);

    int newQuantity = selectedProduct!.quantity + addQty;

    await DatabaseHelper.instance.updateQuantity(
  selectedProduct!.id!,
  newQuantity,
);

await DatabaseHelper.instance.addHistory(
  "Stock In",
  selectedProduct!.name,
  "Added $addQty item(s)",
);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Stock updated successfully"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock In"),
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
                  child: Text(product.name),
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
                labelText: "Quantity to Add",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: stockIn,
                child: const Text(
                  "Stock In",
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