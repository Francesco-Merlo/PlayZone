import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';

class ProfiloTab extends StatelessWidget {
  final User? user;
  final VoidCallback onLogout;

  const ProfiloTab({super.key, required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 65,
              backgroundImage: NetworkImage(
                'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
              ),
            ),
            const SizedBox(height: 20),
            // Mostra la VERA email dell'utente loggato
            Text(
              user?.email ?? 'giocatore@playzone.it',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '4.8/5 ⭐ Affidabilità',
              style: TextStyle(color: Colors.amber),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statWidget("0", "Creati"),
                _statWidget("0", "Partecipati"),
                _statWidget("0", "Vinti"),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statWidget(String n, String t) => Column(
    children: [
      Text(
        n,
        style: const TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(t, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    ],
  );
}
