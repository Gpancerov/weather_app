import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Funkcija duomenų išvalymui ir išėjimui
  Future<void> _handleLogout(BuildContext context) async {
    try {
      // 1. Išvalome lokalų saugojimą (Shared Preferences)
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // 2. IŠEINAME iš Firebase (Tai svarbiausia dalis!)
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        // Priverstinai uždarome modalinį langą (dialogą)
        Navigator.of(context, rootNavigator: true).pop();
        
        // Parodome patvirtinimą
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Вы вышли из аккаунта. Локальные данные очищены.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      debugPrint('Ошибка при выходе: $e');
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Neleidžiame uždaryti paspaudus šone
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Выход из системы'),
          content: const Text('Вы уверены, что хотите выйти? Последний выбранный город будет сброшен.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () => _handleLogout(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Выйти', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          
          const ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text('Тема оформления'),
            subtitle: Text('Светлая'),
            trailing: Icon(Icons.chevron_right),
          ),
          
          const ListTile(
            leading: Icon(Icons.language_outlined),
            title: Text('Язык приложения'),
            subtitle: Text('Русский'),
            trailing: Icon(Icons.chevron_right),
          ),
          
          const Divider(),
          
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('О приложении'),
            subtitle: Text('Версия 1.0.0'),
          ),

          const SizedBox(height: 20),

          // Išėjimo mygtukas (Logout)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 0,
              color: Colors.red.shade50,
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Выйти из профиля',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                onTap: () => _showLogoutDialog(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

