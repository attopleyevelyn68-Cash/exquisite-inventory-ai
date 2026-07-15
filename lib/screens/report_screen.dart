import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
 State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int totalProducts = 0;
  int totalStock = 0;
  double inventoryValue = 0;
  int lowStock = 0;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    totalProducts = await DatabaseHelper.instance.getTotalProducts();
    totalStock = await DatabaseHelper.instance.getTotalStock();
    inventoryValue = await DatabaseHelper.instance.getInventoryValue();
    lowStock = await DatabaseHelper.instance.getLowStockCount();

    setState(() {});
  }

  Widget reportTile(
    IconData icon,
    Color color,
    String title,
    String value,
  ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: color,
          size: 35,
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventory Report"),
      ),
      body: RefreshIndicator(
        onRefresh: loadReport,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            reportTile(
              Icons.inventory,
              Colors.blue,
              "Total Products",
              totalProducts.toString(),
            ),
            reportTile(
              Icons.storage,
              Colors.green,
              "Total Stock",
              totalStock.toString(),
            ),
            reportTile(
              Icons.attach_money,
              Colors.orange,
              "Inventory Value",
              "GH₵${inventoryValue.toStringAsFixed(2)}",
            ),
            reportTile(
              Icons.warning,
              Colors.red,
              "Low Stock Products",
              lowStock.toString(),
            ),
          ],
        ),
      ),
    );
  }
}