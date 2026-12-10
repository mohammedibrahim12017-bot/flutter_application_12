import 'dart:convert';

class CanteenItem {
  final String id;
  final String name;
  final double quantity;
  final double buyPricePerUnit;
  final double sellPricePerUnit;

  CanteenItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.buyPricePerUnit,
    required this.sellPricePerUnit,
  });

  double get totalBuy => quantity * buyPricePerUnit;
  double get TotalSales => quantity * sellPricePerUnit;
  double get profit => TotalSales - totalBuy;

  // تحويل الكائن إلى Map لتخزينه
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'buyPricePerUnit': buyPricePerUnit,
    'sellPricePerUnit': sellPricePerUnit,
  };

  // إنشاء كائن من الـ Map المسترجعة من الذاكرة
  factory CanteenItem.fromJson(Map<String, dynamic> json) => CanteenItem(
    id: json['id'],
    name: json['name'],
    quantity: json['quantity'],
    buyPricePerUnit: json['buyPricePerUnit'],
    sellPricePerUnit: json['sellPricePerUnit'],
  );
}
