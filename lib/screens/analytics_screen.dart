import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, int> categoryStats = {};

  bool loading = true;

  int totalProducts = 0;
  int totalStock = 0;
  int lowStock = 0;
  double inventoryValue = 0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    categoryStats =
        await DatabaseHelper.instance.getCategoryStatistics();

    totalProducts =
        await DatabaseHelper.instance.getTotalProducts();

    totalStock =
        await DatabaseHelper.instance.getTotalStock();

    lowStock =
        await DatabaseHelper.instance.getLowStockCount();

    inventoryValue =
        await DatabaseHelper.instance.getInventoryValue();

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(icon, color: color, size: 38),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(title),
          ],
        ),
      ),
    );
  }

  List<Color> colors = [
  Colors.blue,
  Colors.red,
  Colors.green,
  Colors.orange,
  Colors.purple,
  Colors.teal,
  Colors.indigo,
  Colors.amber,
];

List<BarChartGroupData> getBars() {
  int index = 0;

  return categoryStats.entries.map((entry) {
    final color = colors[index % colors.length];

    final bar = BarChartGroupData(
      x: index,
      barRods: [
        BarChartRodData(
          toY: entry.value.toDouble(),
          width: 28,
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );

    index++;

    return bar;
  }).toList();
}

List<PieChartSectionData> getPieSections() {
  final colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.indigo,
    Colors.amber,
  ];

  int index = 0;

  return categoryStats.entries.map((entry) {
    return PieChartSectionData(
      color: colors[index++ % colors.length],
      value: entry.value.toDouble(),
      title: entry.value.toString(),
      radius: 90,
      titleStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }).toList();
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
        title: const Text("Analytics Dashboard"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          /// SUMMARY
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.5,
            children: [

              statCard(
                "Products",
                totalProducts.toString(),
                Icons.inventory,
                Colors.blue,
              ),

              statCard(
                "Stock",
                totalStock.toString(),
                Icons.shopping_cart,
                Colors.green,
              ),

              statCard(
                "Inventory Value",
                "GH₵${inventoryValue.toStringAsFixed(0)}",
                Icons.attach_money,
                Colors.orange,
              ),

              statCard(
                "Low Stock",
                lowStock.toString(),
                Icons.warning,
                Colors.red,
              ),
            ],
          ),

          const SizedBox(height: 40),

const Text(
  "Category Distribution",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 20),

SizedBox(
  height: 320,
  child: PieChart(
    PieChartData(
      sections: getPieSections(),
      sectionsSpace: 3,
      centerSpaceRadius: 45,
    ),
  ),
),

          const SizedBox(height: 30),

          const Text(
            "Products by Category",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 350,
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),

                gridData: FlGridData(show: true),

                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,

                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= categoryStats.length) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            categoryStats.keys.elementAt(value.toInt()),
                            style: const TextStyle(fontSize: 11),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                barGroups: getBars(),
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            "Category Summary",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            elevation: 5,
            child: Column(
              children: categoryStats.entries.map((entry) {
                return ListTile(
                  leading: const Icon(Icons.category),

                  title: Text(entry.key),

                  trailing: Text(
                    "${entry.value} products",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}