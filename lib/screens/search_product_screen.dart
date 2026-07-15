import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import 'barcode_scanner_screen.dart';

class SearchProductScreen extends StatefulWidget {
  const SearchProductScreen({super.key});

  @override
  State<SearchProductScreen> createState() => _SearchProductScreenState();
}

class _SearchProductScreenState extends State<SearchProductScreen> {
  List<Product> products = [];
  final TextEditingController searchController = TextEditingController();

  Future<void> searchProducts(String keyword) async {
    final data = await DatabaseHelper.instance.searchProducts(keyword);

    setState(() {
      products = data;
    });
  }

  @override
  void initState() {
    super.initState();
    searchProducts('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text("Search Product"),
  actions: [
    IconButton(
      icon: const Icon(Icons.qr_code_scanner),
      onPressed: () async {
        final barcode = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BarcodeScannerScreen(),
          ),
        );

        if (barcode != null) {
  searchController.text = barcode;
  searchProducts(barcode);
}
      },
    ),
  ],
),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [

            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search by product name...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                searchProducts(value);
              },
            ),

            const SizedBox(height: 15),

            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  Product product = products[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.inventory),
                      title: Text(product.name),
                      subtitle: Text(
                        "Category: ${product.category}\n"
                        "Quantity: ${product.quantity}\n"
                        "Price: GH₵${product.price}",
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}