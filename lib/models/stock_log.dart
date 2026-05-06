class StockLog {
  final String id;
  final String productId;
  final String type;
  final int quantity;
  final DateTime date;

  StockLog({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'type': type,
    'quantity': quantity,
    'date': date.toIso8601String(),
  };

  factory StockLog.fromJson(Map<String, dynamic> json) {
    return StockLog(
      id: json['id'],
      productId: json['productId'],
      type: json['type'],
      quantity: json['quantity'],
      date: DateTime.parse(json['date']),
    );
  }
}
