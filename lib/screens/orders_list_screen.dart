import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import 'chat_screen.dart';

class OrdersListScreen extends StatelessWidget {
  OrdersListScreen({super.key});

  final OrderService orderService = OrderService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Заказы"),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getOpenOrders(),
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
              child: Text("Нет доступных заказов"),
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

                      const SizedBox(height: 10),

                      Row(
                        children: [

                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {

                                await orderService.acceptOrder(order.id);

                                if (!context.mounted) return;

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      orderId: order.id,
                                    ),
                                  ),
                                );

                              },
                              child: const Text("Взять заказ"),
                            ),
                          ),

                        ],
                      )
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