import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import 'edit_product_screen.dart';

class ViewProductsScreen extends StatefulWidget {
  const ViewProductsScreen({super.key});

  @override
  State<ViewProductsScreen> createState() => _ViewProductsScreenState();
}

class _ViewProductsScreenState extends State<ViewProductsScreen> {
  List<Product> products = [];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Products"),
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "No Products Found",
                style: TextStyle(fontSize: 20),
              ),
            )
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
  onTap: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductScreen(
          product: product,
        ),
      ),
    );

    if (result == true) {
      loadProducts();
    }
  },

  leading: const Icon(Icons.inventory),
                    title: Text(product.name),
                    subtitle: Text(
                      "Category: ${product.category}\n"
                      "Quantity: ${product.quantity}\n"
                      "Price: GH₵${product.price}",
                    ),
                    trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(
      "GH₵${product.totalValue}",
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
    ),
    IconButton(
      icon: const Icon(
        Icons.delete,
        color: Colors.red,
      ),
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Delete Product"),
            content: Text(
              "Are you sure you want to delete '${product.name}'?",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text("Delete"),
              ),
            ],
          ),
        );

        if (confirm != true) return;

        await DatabaseHelper.instance.addHistory(
  "Moved to Recycle Bin",
  product.name,
  "Product moved to recycle bin",
);
        await DatabaseHelper.instance.moveToRecycleBin(product.id!);

        await loadProducts();
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
  content: Text("Product moved to Recycle Bin"),
)
        );
      },
    ),
  ],
  ),
                  ),
                );
              },
            ),
    );
  }
}