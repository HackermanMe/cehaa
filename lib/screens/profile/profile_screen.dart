import 'package:cehaa/screens/auth/login_screen.dart';
import 'package:cehaa/screens/favorites/favorites_screen.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Implémenter les paramètres
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 50,
            child: Icon(Icons.person, size: 50),
          ),
          const SizedBox(height: 16),
          const Text(
            'Utilisateur',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'Activité récente',
            icon: Icons.history,
            onTap: () {
              // TODO: Implémenter l'historique
            },
          ),
          _buildSection(
            title: 'Favoris',
            icon: Icons.favorite,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
          _buildSection(
            title: 'Téléchargements',
            icon: Icons.download,
            onTap: () {
              // TODO: Implémenter les téléchargements
            },
          ),
          _buildSection(
            title: 'Paramètres',
            icon: Icons.settings,
            onTap: () {
              // TODO: Implémenter les paramètres
            },
          ),
          _buildSection(
            title: 'Déconnexion',
            icon: Icons.logout,
            onTap: () {
              // TODO: Implémenter la déconnexion
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
} 