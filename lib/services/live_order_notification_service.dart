import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LiveOrderNotificationService {
  StreamSubscription<QuerySnapshot>? _subscription;
  final Set<String> _knownOrderIds = {};

  void start({
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    _subscription?.cancel();

    _subscription = FirebaseFirestore.instance
        .collection('orders')
        .where('status', isEqualTo: 'open')
        .snapshots()
        .listen((snapshot) {
      for (final doc in snapshot.docs) {
        final id = doc.id;
        final data = doc.data();

        if (_knownOrderIds.contains(id)) {
          continue;
        }

        _knownOrderIds.add(id);

        final context = navigatorKey.currentContext;
        if (context == null) return;

        Future.delayed(const Duration(milliseconds: 300), () {
          final currentContext = navigatorKey.currentContext;
          if (currentContext == null) return;

          showDialog(
            context: currentContext,
            builder: (_) => AlertDialog(
              title: const Text("Новый заказ"),
              content: Text(
                "${data['service'] ?? ''}\n"
                    "${data['description'] ?? ''}\n"
                    "Цена: ${data['price'] ?? ''} тг",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(currentContext),
                  child: const Text("Закрыть"),
                ),
              ],
            ),
          );
        });
      }
    });
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }
}