import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/history.dart';

class DatabaseHelper {
  static Database? _database;

  DatabaseHelper._init();

  static final DatabaseHelper instance = DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    
    print("Database Path: $path");

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        action TEXT NOT NULL,
        productName TEXT NOT NULL,
        details TEXT NOT NULL,
        date TEXT NOT NULL
      )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
      ALTER TABLE products
      ADD COLUMN isDeleted INTEGER NOT NULL DEFAULT 0
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE products(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  productId TEXT NOT NULL,
  barcode TEXT NOT NULL,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  quantity INTEGER NOT NULL,
  price REAL NOT NULL,
  isDeleted INTEGER NOT NULL DEFAULT 0
)
''');

    await db.execute('''
    CREATE TABLE history(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      action TEXT NOT NULL,
      productName TEXT NOT NULL,
      details TEXT NOT NULL,
      date TEXT NOT NULL
    )
    ''');
  }

  // ==========================
  // PRODUCT METHODS
  // ==========================

  Future<int> insertProduct(Product product) async {
    final db = await database;

    return await db.insert(
      'products',
      product.toMap(),
    );
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;

    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateQuantity(int id, int quantity) async {
    final db = await database;

    return await db.update(
      'products',
      {
        'quantity': quantity,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Product>> getProducts() async {
    final db = await database;

    final maps = await db.query(
      'products',
      where: 'isDeleted = ?',
      whereArgs: [0],
    );

    return List.generate(
      maps.length,
      (index) => Product.fromMap(maps[index]),
    );
  }

  Future<List<Product>> searchProducts(String keyword) async {
  final db = await database;

  final maps = await db.query(
    'products',
    where: '''
      (name LIKE ? OR
       productId LIKE ? OR
       barcode LIKE ?)
       AND isDeleted = ?
    ''',
    whereArgs: [
      '%$keyword%',
      '%$keyword%',
      '%$keyword%',
      0,
    ],
  );

  return List.generate(
    maps.length,
    (index) => Product.fromMap(maps[index]),
  );
}

  // ==========================
  // REPORT METHODS
  // ==========================

  Future<int> getTotalProducts() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM products WHERE isDeleted = 0',
    );

    return result.first['total'] as int;
  }

  Future<int> getTotalStock() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(quantity) AS total FROM products WHERE isDeleted = 0',
    );

    return (result.first['total'] ?? 0) as int;
  }

 Future<int> getNextProductNumber() async {
  final db = await database;

  final result = await db.rawQuery('''
    SELECT productId
    FROM products
    ORDER BY id DESC
    LIMIT 1
  ''');

  if (result.isEmpty) {
    return 1;
  }

  final lastId = result.first['productId'].toString();

  final number = int.parse(
    lastId.replaceAll('PRD', ''),
  );

  return number + 1;
}
 
  Future<double> getInventoryValue() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(quantity * price) AS total FROM products WHERE isDeleted = 0',
    );

    final total = result.first['total'];

    if (total == null) {
      return 0.0;
    }

    return (total as num).toDouble();
  }

  Future<int> getLowStockCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM products WHERE quantity < 5 AND isDeleted = 0',
    );

    return result.first['total'] as int;
  }

  // ==========================
// RECYCLE BIN METHODS
// ==========================

Future<int> moveToRecycleBin(int id) async {
  final db = await database;

  return await db.update(
    'products',
    {
      'isDeleted': 1,
    },
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<int> restoreProduct(int id) async {
  final db = await database;

  return await db.update(
    'products',
    {
      'isDeleted': 0,
    },
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<int> deleteForever(int id) async {
  final db = await database;

  return await db.delete(
    'products',
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<List<Product>> getDeletedProducts() async {
  final db = await database;

  final maps = await db.query(
    'products',
    where: 'isDeleted = ?',
    whereArgs: [1],
  );

  return List.generate(
    maps.length,
    (index) => Product.fromMap(maps[index]),
  );
}

  // ==========================
  // HISTORY METHODS
  // ==========================

  Future<void> addHistory(
    String action,
    String productName,
    String details,
  ) async {
    final db = await database;

    await db.insert(
      'history',
      {
        'action': action,
        'productName': productName,
        'details': details,
        'date': DateTime.now().toString(),
      },
    );
  }

  Future<List<History>> getHistory() async {
    final db = await database;

    final maps = await db.query(
      'history',
      orderBy: 'id DESC',
    );

    return List.generate(
      maps.length,
      (index) => History.fromMap(maps[index]),
    );
  }

  Future<Map<String, int>> getCategoryStatistics() async {
  final db = await database;

  final result = await db.rawQuery('''
    SELECT category, COUNT(*) as total
    FROM products
    WHERE isDeleted = 0
    GROUP BY category
  ''');

  Map<String, int> stats = {};

  for (var row in result) {
    stats[row['category'].toString()] =
        row['total'] as int;
  }

  return stats;
}

Future<Map<String, double>> getInventoryValueByCategory() async {
  final db = await database;

  final result = await db.rawQuery('''
    SELECT category,
    SUM(quantity * price) as value
    FROM products
    WHERE isDeleted = 0
    GROUP BY category
  ''');

  Map<String, double> stats = {};

  for (var row in result) {
    stats[row['category'].toString()] =
        (row['value'] as num).toDouble();
  }

  return stats;
}
}