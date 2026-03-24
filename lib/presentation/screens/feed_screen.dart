import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/post_model.dart';
import 'user_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isPublishing = false;

  // 🔥 FUNKCIJA: Skelbiame postą su TIKRAIS tavo duomenimis ir paskutiniu ieškotu miestu
  Future<void> _publishPost() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _commentController.text.trim().isEmpty) return;

    setState(() => _isPublishing = true);

    try {
      // 1. Gauname tavo profilio duomenis pagal UID
      final profileDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // 2. Gauname paskutinį ieškotą miestą iš Shared Preferences
      final prefs = await SharedPreferences.getInstance();
      String lastCity = prefs.getString('last_city') ?? 'Vilnius';

      String currentName = "Аноним";
      String currentPhoto = "https://pravatar.cc";

      if (profileDoc.exists) {
        currentName = profileDoc.data()?['name'] ?? "Аноним";
        currentPhoto = profileDoc.data()?['photoUrl'] ?? "https://pravatar.cc";
      }

      // 3. Siunčiame postą į Firebase
      await FirebaseFirestore.instance.collection('posts').add({
        'userName': currentName,
        'userPhoto': currentPhoto,
        'cityName': lastCity, // Čia dabar bus tavo ieškotas miestas
        'comment': _commentController.text.trim(),
        'temp': 20.0, // Galima patobulinti imant iš WeatherViewModel
        'timestamp': FieldValue.serverTimestamp(),
      });

      _commentController.clear();
      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запись опубликована!')),
      );
    } catch (e) {
      debugPrint("Ошибка публикации: $e");
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Лента погоды'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Ошибка загрузки'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              
              final post = PostModel(
                userName: data['userName'] ?? 'Аноним',
                userPhoto: data['userPhoto'] ?? 'https://pravatar.cc',
                cityName: data['cityName'] ?? 'Unknown',
                comment: data['comment'] ?? '',
                temp: (data['temp'] ?? 0).toDouble(),
              );

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => UserDetailScreen(post: post)),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(post.userPhoto),
                  ),
                  title: Text("${post.userName} в ${post.cityName}"),
                  subtitle: Text(post.comment),
                  trailing: Text("${post.temp.toStringAsFixed(1)}°C"),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPostModal(context),
        label: const Text("Поделиться"),
        icon: const Icon(Icons.add_comment),
      ),
    );
  }

  void _showAddPostModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Опубликовать погоду", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "Как погода в вашем городе?",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPublishing ? null : _publishPost, 
                  child: _isPublishing 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text("Опубликовать"),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
