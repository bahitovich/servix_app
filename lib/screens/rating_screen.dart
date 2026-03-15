import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatingScreen extends StatefulWidget {
  final String orderId;

  const RatingScreen({super.key, required this.orderId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int selectedRating = 5;
  final TextEditingController reviewController = TextEditingController();

  Future<void> saveReview() async {
    final reviewText = reviewController.text.trim();

    await FirebaseFirestore.instance.collection('reviews').add({
      'orderId': widget.orderId,
      'rating': selectedRating,
      'review': reviewText,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({'status': 'completed'});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Отзыв сохранён")),
      );

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Оценка заказа"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Оцените работу",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              value: selectedRating,
              items: const [
                DropdownMenuItem(value: 1, child: Text("1")),
                DropdownMenuItem(value: 2, child: Text("2")),
                DropdownMenuItem(value: 3, child: Text("3")),
                DropdownMenuItem(value: 4, child: Text("4")),
                DropdownMenuItem(value: 5, child: Text("5")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedRating = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Оценка",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: reviewController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Отзыв",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveReview,
              child: const Text("Сохранить отзыв"),
            ),
          ],
        ),
      ),
    );
  }
}