import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class CompletedOrdersScreen extends StatelessWidget {
  CompletedOrdersScreen({super.key});

  final OrderService orderService = OrderService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("История заказов"),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getCompletedOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text("Ошибка: ${snapshot.error}"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = snapshot.data!;

          if (orders.isEmpty) {
            return const Center(
              child: Text("Завершённых заказов пока нет"),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.service,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(order.description),
                      const SizedBox(height: 6),
                      Text("Цена: ${order.price} тг"),
                      const SizedBox(height: 6),
                      Text("Адрес: ${order.address}"),
                      const SizedBox(height: 8),
                      const Text(
                        "Статус: завершён",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}