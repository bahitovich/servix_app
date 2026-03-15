import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/order_service.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final OrderService _orderService = OrderService();

  String selectedService = "Сантехник";
  double? currentLat;
  double? currentLng;
  bool isLoadingLocation = false;
  bool isSaving = false;

  Future<void> getCurrentLocation() async {
    if (isLoadingLocation) return;

    setState(() {
      isLoadingLocation = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          isLoadingLocation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Включи геолокацию на устройстве")),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          isLoadingLocation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Нет разрешения на геолокацию")),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      currentLat = position.latitude;
      currentLng = position.longitude;

      final placemarks = await placemarkFromCoordinates(
        currentLat!,
        currentLng!,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        final parts = <String>[
          if ((place.country ?? '').trim().isNotEmpty) place.country!.trim(),
          if ((place.administrativeArea ?? '').trim().isNotEmpty)
            place.administrativeArea!.trim(),
          if ((place.locality ?? '').trim().isNotEmpty) place.locality!.trim(),
          if ((place.street ?? '').trim().isNotEmpty) place.street!.trim(),
          if ((place.subThoroughfare ?? '').trim().isNotEmpty)
            place.subThoroughfare!.trim(),
        ];

        addressController.text = parts.join(', ');
      } else {
        addressController.text =
        "${currentLat!.toStringAsFixed(6)}, ${currentLng!.toStringAsFixed(6)}";
      }

      if (!mounted) return;
      setState(() {
        isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Местоположение определено")),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка геолокации: $e")),
      );
    }
  }

  Future<void> saveOrder() async {
    if (isSaving) return;

    final description = descriptionController.text.trim();
    final price = priceController.text.trim();
    final address = addressController.text.trim();

    if (description.isEmpty || price.isEmpty || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Заполни все поля")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await _orderService.createOrder(
        service: selectedService,
        description: description,
        price: price,
        address: address,
        lat: currentLat ?? 50.4111,
        lng: currentLng ?? 80.2275,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Заказ опубликован")),
      );

      descriptionController.clear();
      priceController.clear();
      addressController.clear();

      setState(() {
        currentLat = null;
        currentLng = null;
        isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка сохранения заказа: $e")),
      );
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    priceController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Создать заказ"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedService,
              items: const [
                DropdownMenuItem(value: "Сантехник", child: Text("Сантехник")),
                DropdownMenuItem(value: "Электрик", child: Text("Электрик")),
                DropdownMenuItem(value: "Уборка", child: Text("Уборка")),
                DropdownMenuItem(value: "Грузчики", child: Text("Грузчики")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedService = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Тип услуги",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: "Описание работы",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Цена",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Адрес",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoadingLocation ? null : getCurrentLocation,
              child: Text(
                isLoadingLocation
                    ? "Получаем адрес..."
                    : "Определить местоположение",
              ),
            ),
            const SizedBox(height: 12),
            Text(
              currentLat != null && currentLng != null
                  ? "Координаты: $currentLat, $currentLng"
                  : "Координаты пока не выбраны",
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: isSaving ? null : saveOrder,
              child: Text(
                isSaving ? "Сохраняем..." : "Опубликовать заказ",
              ),
            ),
          ],
        ),
      ),
    );
  }
}