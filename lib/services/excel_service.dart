import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

import '../database/database_helper.dart';
import '../models/product.dart';

class ExcelService {
  static Future<String> exportInventory() async {
    final workbook = xlsio.Workbook();

    final sheet = workbook.worksheets[0];

    sheet.name = "Inventory Report";

    // Title
    sheet.getRangeByName('A1').setText("Exquisite Inventory AI");
    sheet.getRangeByName('A2').setText("Inventory Report");

    sheet.getRangeByName('A4').setText("Product ID");
    sheet.getRangeByName('B4').setText("Product");
    sheet.getRangeByName('C4').setText("Category");
    sheet.getRangeByName('D4').setText("Quantity");
    sheet.getRangeByName('E4').setText("Unit Price");
    sheet.getRangeByName('F4').setText("Total Value");

    final products = await DatabaseHelper.instance.getProducts();

    int row = 5;

    for (Product product in products) {
      sheet.getRangeByName('A$row').setText(product.productId);
      sheet.getRangeByName('B$row').setText(product.name);
      sheet.getRangeByName('C$row').setText(product.category);
      sheet.getRangeByName('D$row').setNumber(product.quantity.toDouble());
      sheet.getRangeByName('E$row').setNumber(product.price);
      sheet.getRangeByName('F$row').setNumber(product.totalValue);

      row++;
    }

    row += 2;

    sheet.getRangeByName('A$row').setText("Total Products");
    sheet.getRangeByName('B$row').setNumber(products.length.toDouble());

    row++;

    int totalStock = 0;
    double totalValue = 0;

    for (var product in products) {
      totalStock += product.quantity;
      totalValue += product.totalValue;
    }

    sheet.getRangeByName('A$row').setText("Total Stock");
    sheet.getRangeByName('B$row').setNumber(totalStock.toDouble());

    row++;

    sheet.getRangeByName('A$row').setText("Inventory Value");
    sheet.getRangeByName('B$row').setNumber(totalValue);

    final bytes = workbook.saveAsStream();

    workbook.dispose();

    final directory = await getApplicationDocumentsDirectory();

    final file = File("${directory.path}/Inventory_Report.xlsx");

    await file.writeAsBytes(bytes, flush: true);

    return file.path;
  }
}