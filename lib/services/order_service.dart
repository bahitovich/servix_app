import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _firestore.collection('orders');

  Future<void> createOrder({
    required String service,
    required String description,
    required String price,
    required String address,
    required double lat,
    required double lng,
  }) async {
    await _ordersRef.add({
      'service': service,
      'description': description,
      'price': price,
      'address': address,
      'status': 'open',
      'lat': lat,
      'lng': lng,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<OrderModel>> getOpenOrders() {
    return _ordersRef
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Stream<List<OrderModel>> getAcceptedOrders() {
    return _ordersRef
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Stream<List<OrderModel>> getCompletedOrders() {
    return _ordersRef
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> acceptOrder(String orderId) async {
    await _ordersRef.doc(orderId).update({
      'status': 'accepted',
    });
  }

  Future<void> completeOrder(String orderId) async {
    await _ordersRef.doc(orderId).update({
      'status': 'completed',
    });
  }

  Future<void> cancelOrder(String orderId) async {
    await _ordersRef.doc(orderId).update({
      'status': 'cancelled',
    });
  }
}