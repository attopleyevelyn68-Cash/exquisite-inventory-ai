class History {
  final int? id;
  final String action;
  final String productName;
  final String details;
  final String date;

  History({
    this.id,
    required this.action,
    required this.productName,
    required this.details,
    required this.date,
  });

  factory History.fromMap(Map<String, dynamic> map) {
    return History(
      id: map['id'],
      action: map['action'],
      productName: map['productName'],
      details: map['details'],
      date: map['date'],
    );
  }
}