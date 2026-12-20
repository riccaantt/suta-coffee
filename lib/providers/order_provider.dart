
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/database_helper.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> orders = [];
  bool isLoading = false;
  String? error;

  Future<void> loadOrders() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      orders = await DatabaseHelper.instance.getOrders();
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addOrder(OrderModel order) async {
    await DatabaseHelper.instance.insertOrder(order);
    await loadOrders();
  }

  Future<void> updateOrder(OrderModel order) async {
    await DatabaseHelper.instance.updateOrder(order);
    await loadOrders();
  }

  Future<void> deleteOrder(int id) async {
    await DatabaseHelper.instance.deleteOrder(id);
    await loadOrders();
  }
}
