import 'package:uuid/uuid.dart';

class BarcodeGenerator {
  static const Uuid _uuid = Uuid();

  static String generateBarcode() {
    return _uuid.v4().replaceAll('-', '').substring(0, 12).toUpperCase();
  }

  static String generateProductId() {
    return "PRD${DateTime.now().millisecondsSinceEpoch}";
  }
} 