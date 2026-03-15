import 'package:flutter/material.dart';
import 'create_order_screen.dart';
import 'orders_list_screen.dart';
import 'map_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';
import 'completed_orders_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Servix"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: Icon(Icons.plumbing),
            title: Text("Сантехник"),
          ),
          const ListTile(
            leading: Icon(Icons.electrical_services),
            title: Text("Электрик"),
          ),
          const ListTile(
            leading: Icon(Icons.cleaning_services),
            title: Text("Уборка"),
          ),
          const ListTile(
            leading: Icon(Icons.local_shipping),
            title: Text("Грузчики"),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Профиль мастера"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("История заказов"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CompletedOrdersScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "create",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateOrderScreen(),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "orders",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrdersListScreen(),
                ),
              );
            },
            child: const Icon(Icons.list),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "map",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MapScreen(),
                ),
              );
            },
            child: const Icon(Icons.map),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "myOrders",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyOrdersScreen(),
                ),
              );
            },
            child: const Icon(Icons.work),
          ),
        ],
      ),
    );
  }
}