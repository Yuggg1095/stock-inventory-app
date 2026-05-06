class Product {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final int minThreshold;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.minThreshold,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'quantity': quantity,
    'minThreshold': minThreshold,
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      quantity: json['quantity'],
      minThreshold: json['minThreshold'],
    );
  }
}
