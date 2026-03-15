import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';
import 'chat_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  final OrderService orderService = OrderService();

  double? userLat;
  double? userLng;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      userLat = position.latitude;
      userLng = position.longitude;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (userLat == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Заказы рядом"),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getOpenOrders(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = snapshot.data!;

          List<Marker> markers = [];

          for (var order in orders) {

            double distance = Geolocator.distanceBetween(
              userLat!,
              userLng!,
              order.lat,
              order.lng,
            );

            double km = distance / 1000;

            if (km <= 5) {

              markers.add(
                Marker(
                  point: LatLng(order.lat, order.lng),
                  width: 80,
                  height: 80,
                  child: IconButton(
                    icon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                    onPressed: () {

                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(order.service),
                          content: Text(
                            "${order.description}\n\nЦена: ${order.price} тг\n\nРасстояние: ${km.toStringAsFixed(2)} км",
                          ),
                          actions: [

                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text("Закрыть"),
                            ),

                            ElevatedButton(
                              onPressed: () async {

                                await orderService.acceptOrder(order.id);

                                if (!context.mounted) return;

                                Navigator.pop(context);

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

                          ],
                        ),
                      );

                    },
                  ),
                ),
              );

            }
          }

          markers.add(
            Marker(
              point: LatLng(userLat!, userLng!),
              width: 80,
              height: 80,
              child: const Icon(
                Icons.my_location,
                color: Colors.blue,
                size: 35,
              ),
            ),
          );

          return FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(userLat!, userLng!),
              initialZoom: 13,
            ),
            children: [

              TileLayer(
                urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.example.servix_app",
              ),

              MarkerLayer(
                markers: markers,
              ),

            ],
          );
        },
      ),
    );
  }
}