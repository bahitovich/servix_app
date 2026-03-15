import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget buildStars(double rating) {
    int fullStars = rating.round();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
            (index) => Icon(
          index < fullStars ? Icons.star : Icons.star_border,
          color: Colors.orange,
          size: 28,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Профиль мастера"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('reviews').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text("Ошибка: ${snapshot.error}"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reviews = snapshot.data!.docs;

          if (reviews.isEmpty) {
            return const Center(
              child: Text("Пока нет отзывов"),
            );
          }

          double totalRating = 0;

          for (var review in reviews) {
            final data = review.data() as Map<String, dynamic>;
            totalRating += (data['rating'] ?? 0).toDouble();
          }

          final averageRating = totalRating / reviews.length;

          return Column(
            children: [
              const SizedBox(height: 30),

              const Icon(
                Icons.person,
                size: 80,
                color: Colors.grey,
              ),

              const SizedBox(height: 10),

              const Text(
                "Мастер",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              buildStars(averageRating),

              const SizedBox(height: 8),

              Text("Отзывов: ${reviews.length}"),

              const Divider(height: 40),

              Expanded(
                child: ListView.builder(
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final data =
                    reviews[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading:
                        const Icon(Icons.star, color: Colors.orange),
                        title: Text("Оценка: ${data['rating']}"),
                        subtitle: Text(data['review'] ?? ""),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}