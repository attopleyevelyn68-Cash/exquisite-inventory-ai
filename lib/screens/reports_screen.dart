import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/pdf_service.dart';
import '../services/excel_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int totalProducts = 0;
  int totalStock = 0;
  int lowStock = 0;
  double inventoryValue = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    totalProducts = await DatabaseHelper.instance.getTotalProducts();
    totalStock = await DatabaseHelper.instance.getTotalStock();
    lowStock = await DatabaseHelper.instance.getLowStockCount();
    inventoryValue = await DatabaseHelper.instance.getInventoryValue();

    setState(() {
      loading = false;
    });
  }

  Widget statCard(
      IconData icon,
      String title,
      String value,
      Color color,
      ) {
    return Card(
      elevation: 5,
      child: ListTile(
        leading: Icon(
          icon,
          color: color,
          size: 35,
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  Widget actionButton(
      IconData icon,
      String title,
      Color color,
      VoidCallback onTap,
      ) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(title),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        onPressed: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports Center"),
      ),
      body: RefreshIndicator(
        onRefresh: loadReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            const Text(
              "Inventory Summary",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            statCard(
              Icons.inventory,
              "Total Products",
              totalProducts.toString(),
              Colors.blue,
            ),

            statCard(
              Icons.shopping_cart,
              "Total Stock",
              totalStock.toString(),
              Colors.green,
            ),

            statCard(
              Icons.attach_money,
              "Inventory Value",
              "GH₵${inventoryValue.toStringAsFixed(2)}",
              Colors.orange,
            ),

            statCard(
              Icons.warning,
              "Low Stock Products",
              lowStock.toString(),
              Colors.red,
            ),

            const SizedBox(height: 30),

            const Divider(),

            const SizedBox(height: 20),

            const Text(
              "Report Actions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            actionButton(
              Icons.picture_as_pdf,
              "Export PDF",
              Colors.red,
                  () async {
                await PdfService.generateReport(
                  totalProducts: totalProducts,
                  totalStock: totalStock,
                  inventoryValue: inventoryValue,
                  lowStock: lowStock,
                );
              },
            ),

            const SizedBox(height: 15),

            actionButton(
  Icons.table_chart,
  "Export Excel",
  Colors.green,
  () async {
    try {
      final filePath = await ExcelService.exportInventory();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Excel report saved successfully!\n$filePath",
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to export Excel: $e"),
        ),
      );
    }
  },
),

            const SizedBox(height: 15),

            actionButton(
              Icons.bar_chart,
              "Charts & Analytics",
              Colors.indigo,
                  () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Charts Module Coming Soon"),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            actionButton(
              Icons.print,
              "Print Report",
              Colors.deepPurple,
                  () async {
                await PdfService.generateReport(
                  totalProducts: totalProducts,
                  totalStock: totalStock,
                  inventoryValue: inventoryValue,
                  lowStock: lowStock,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}