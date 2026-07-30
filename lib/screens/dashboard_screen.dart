import 'package:flutter/material.dart';

import '../database/database_helper.dart';

import 'add_product_screen.dart';
import 'view_products_screen.dart';
import 'search_product_screen.dart';
import 'stock_in_screen.dart';
import 'stock_out_screen.dart';
import 'reports_screen.dart';
import 'history_screen.dart';
import 'low_stock_screen.dart';
import 'recycle_bin_screen.dart';
import 'analytics_screen.dart';
import 'login_screen.dart';
import 'package:exquisite_inventory_ai/widgets/app_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
 
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalProducts = 0;
  int totalStock = 0;
  double inventoryValue = 0;
  int lowStock = 0;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    totalProducts = await DatabaseHelper.instance.getTotalProducts();
    totalStock = await DatabaseHelper.instance.getTotalStock();
    inventoryValue = await DatabaseHelper.instance.getInventoryValue();
    lowStock = await DatabaseHelper.instance.getLowStockCount();

    if (mounted) {
      setState(() {});
    }
  }

  Widget buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),

            const SizedBox(width: 18),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCard(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.blue.shade100,
                child: Icon(
                  icon,
                  color: Colors.blue,
                  size: 30,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


    Widget buildOverviewCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Card(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(.15),
            child: Icon(
              icon,
              color: color,
            ),
          ),

          const SizedBox(height: 20),
        

          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       drawer: Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [

        UserAccountsDrawerHeader(
          accountName: const Text(
            "Exquisite Inventory AI",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          accountEmail: const Text(
            "Smart Inventory Management",
          ),
          currentAccountPicture: const CircleAvatar(
            child: Icon(
              Icons.inventory,
              size: 40,
            ),
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF1565C0),
          ),
        ),

        ListTile(
          leading: const Icon(Icons.dashboard),
          title: const Text("Dashboard"),
          onTap: () {
            Navigator.pop(context);
          },
        ),

        ListTile(
          leading: const Icon(Icons.add_box),
          title: const Text("Add Product"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddProductScreen(),
              ),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.inventory_2),
          title: const Text("View Products"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ViewProductsScreen(),
              ),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.search),
          title: const Text("Search Products"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SearchProductScreen(),
              ),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.bar_chart),
          title: const Text("Reports"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ReportsScreen(),
              ),
            );
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Logout"),
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginPage(),
              ),
              (route) => false,
            );
          },
        ),
      ],
    ),
  ),
      appBar: AppBar(
        title: const Text("Exquisite Inventory AI"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboardData,

        
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Welcome Back 👋",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Exquisite Inventory AI",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Smart Inventory Management System",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
  "Inventory Overview",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 15),

GridView.count(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  crossAxisCount: 2,
  crossAxisSpacing: 15,
  mainAxisSpacing: 15,
  childAspectRatio: 1.8,
  children: [
    buildOverviewCard(
      title: "Products",
      value: totalProducts.toString(),
      icon: Icons.inventory,
      color: Colors.blue,
    ),

    buildOverviewCard(
      title: "Stock",
      value: totalStock.toString(),
      icon: Icons.storage,
      color: Colors.green,
    ),

    buildOverviewCard(
      title: "Value",
      value: "GH₵${inventoryValue.toStringAsFixed(0)}",
      icon: Icons.attach_money,
      color: Colors.orange,
    ),

    buildOverviewCard(
      title: "Low Stock",
      value: lowStock.toString(),
      icon: Icons.warning,
      color: Colors.red,
    ),
  ],
),

            const SizedBox(height: 20),

            const SizedBox(height: 25),

const Text(
  "Quick Actions",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 15),

           GridView.count(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  crossAxisCount: 2,
  crossAxisSpacing: 15,
  mainAxisSpacing: 15,
  childAspectRatio: 1.1,
  children: [
    buildCard(
      context,
      Icons.add_box,
      "Add Product",
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddProductScreen(),
          ),
        ).then((_) => loadDashboardData());
      },
    ),

    buildCard(
      context,
      Icons.inventory_2,
      "View Products",
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ViewProductsScreen(),
          ),
        ).then((_) => loadDashboardData());
      },
    ),

    buildCard(
      context,
      Icons.search,
      "Search",
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SearchProductScreen(),
          ),
        );
      },
    ),

    buildCard(
      context,
      Icons.bar_chart,
      "Reports",
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ReportsScreen(),
          ),
        );
      },
    ),
  ],
),
          ],
        ),
      ),
    );
  }
}
