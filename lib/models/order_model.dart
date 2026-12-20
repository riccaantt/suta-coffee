
import 'dart:convert';

class OrderModel {
  final int? id;
  final String name;
  final String pickup;
  final Map<String, int> items;
  final int total;
  final DateTime date;

  OrderModel({
    this.id,
    required this.name,
    required this.pickup,
    required this.items,
    required this.total,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'pickup': pickup,
      'items': jsonEncode(items),
      'total': total,
      'date': date.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      pickup: map['pickup'] as String,
      items: Map<String, int>.from(
        jsonDecode(map['items'] as String),
      ),
      total: map['total'] as int,
      date: DateTime.parse(map['date'] as String),
    );
  }
}
