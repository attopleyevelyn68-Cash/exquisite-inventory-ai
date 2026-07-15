class Product {
  int? id;
  String productId;
  String name;
  String category;
  int quantity;
  double price;
  int isDeleted;

  Product({
    this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.price,
    this.isDeleted = 0,
  });

  double get totalValue => quantity * price;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'category': category,
      'quantity': quantity,
      'price': price,
      'isDeleted': isDeleted,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      productId: map['productId'],
      name: map['name'],
      category: map['category'],
      quantity: map['quantity'],
      price: (map['price'] as num).toDouble(),
      isDeleted: map['isDeleted'] ?? 0,
    );
  }
}