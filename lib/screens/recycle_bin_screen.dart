import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen> {
  List<Product> deletedProducts = [];

  @override
  void initState() {
    super.initState();
    loadDeletedProducts();
  }

  Future<void> loadDeletedProducts() async {
    final data = await DatabaseHelper.instance.getDeletedProducts();

    setState(() {
      deletedProducts = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recycle Bin"),
      ),
      body: deletedProducts.isEmpty
          ? const Center(
              child: Text(
                "Recycle Bin is empty",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: deletedProducts.length,
              itemBuilder: (context, index) {
                final product = deletedProducts[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      "Category: ${product.category}\n"
                      "Quantity: ${product.quantity}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.restore,
                            color: Colors.green,
                          ),
                          onPressed: () async {
                            await DatabaseHelper.instance.restoreProduct(product.id!);

                            await DatabaseHelper.instance.addHistory(
                              "Restore Product",
                              product.name,
                              "Product restored from Recycle Bin",
                            );

                            await loadDeletedProducts();

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Product restored"),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Delete Forever"),
                                content: Text(
                                  "Permanently delete '${product.name}'?\n\nThis action cannot be undone.",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );

                            if (confirm != true) return;

                            await DatabaseHelper.instance.deleteForever(product.id!);

                            await DatabaseHelper.instance.addHistory(
                              "Deleted Forever",
                              product.name,
                              "Product permanently deleted",
                            );

                            await loadDeletedProducts();

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Product permanently deleted"),
                              ),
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