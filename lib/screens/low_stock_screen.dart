import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({super.key});

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  List<Product> lowStockProducts = [];

  @override
  void initState() {
    super.initState();
    loadLowStockProducts();
  }

  Future<void> loadLowStockProducts() async {
    final products = await DatabaseHelper.instance.getProducts();

    setState(() {
      lowStockProducts =
          products.where((product) => product.quantity < 5).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Low Stock Products"),
      ),
      body: lowStockProducts.isEmpty
          ? const Center(
              child: Text(
                "No low stock products 🎉",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: lowStockProducts.length,
              itemBuilder: (context, index) {
                final product = lowStockProducts[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning,
                      color: Colors.orange,
                    ),
                    title: Text(product.name),
                    subtitle: Text(
                      "Category: ${product.category}\n"
                      "Quantity Left: ${product.quantity}",
                    ),
                    trailing: Text(
                      "GH₵${product.totalValue}",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}