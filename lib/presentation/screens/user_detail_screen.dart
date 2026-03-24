import 'package:flutter/material.dart';
import '../../data/models/post_model.dart';

class UserDetailScreen extends StatelessWidget {
  final PostModel post; // Gauname duomenis iš posto

  const UserDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Профиль ${post.userName}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Аватарка пользователя
            CircleAvatar(
              radius: 60,
              backgroundImage: NetworkImage(post.userPhoto),
            ),
            const SizedBox(height: 16),
            // Имя
            Text(
              post.userName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Локация
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                Text(post.cityName, style: const TextStyle(fontSize: 18)),
              ],
            ),
            const Divider(height: 40, thickness: 1),
            // Статус погоды от этого пользователя
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        "Последняя запись о погоде:",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        post.comment,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${post.temp}°C",
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Подписка оформлена!')),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text("Подписаться"),
            ),
          ],
        ),
      ),
    );
  }
}
