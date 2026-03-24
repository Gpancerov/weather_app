import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  XFile? _pickedFile;
  String? _photoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          _nameController.text = doc.data()?['name'] ?? '';
          _photoUrl = doc.data()?['photoUrl'];
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _isLoading = true);
    try {
      String? uploadedUrl = _photoUrl;
      if (_pickedFile != null) {
        final ref = FirebaseStorage.instance.ref().child('profiles/${user.uid}.png');
        if (kIsWeb) {
          await ref.putData(await _pickedFile!.readAsBytes(), SettableMetadata(contentType: 'image/png'));
        }
        uploadedUrl = await ref.getDownloadURL();
      }
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': _nameController.text.trim(),
        'photoUrl': uploadedUrl,
      }, SetOptions(merge: true));
      setState(() => _photoUrl = uploadedUrl);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профиль сохранён!')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          GestureDetector(
            onTap: () async {
              final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
              if (picked != null) setState(() => _pickedFile = picked);
            },
            child: CircleAvatar(
              radius: 60,
              backgroundImage: _pickedFile != null ? NetworkImage(_pickedFile!.path) : (_photoUrl != null ? NetworkImage(_photoUrl!) : null) as ImageProvider?,
              child: (_pickedFile == null && _photoUrl == null) ? const Icon(Icons.camera_alt, size: 40) : null,
            ),
          ),
          const SizedBox(height: 20),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Ваше имя', border: OutlineInputBorder())),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _saveProfile, child: const Text('СОХРАНИТЬ')),
        ]),
      ),
    );
  }
}
