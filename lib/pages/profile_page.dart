import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = '';
  String email = '';
  String role = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final data = doc.data();
    if (data != null) {
      setState(() {
        name = data['name'] ?? '-';
        email = data['email'] ?? user.email ?? '-';
        role = data['role'] ?? 'user';
        isLoading = false;
      });
    } else {
      setState(() {
        email = user.email ?? '-';
        name = '-';
        role = 'user';
        isLoading = false;
      });
    }
  }

  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: const Text('ຂໍ້ມູນສ່ວນຕົວ', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Icon(Icons.account_circle, size: 100, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            Text('ຊື່: $name',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('ອີເມວ: $email',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            if (role == 'admin') ...[
              const SizedBox(height: 8),
              const Text('ສີດ: ຜູ້ດູແລລະບົບ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],

            const SizedBox(height: 30),

            if (role == 'user')
              ElevatedButton.icon(
                icon: const Icon(Icons.favorite),
                label: const Text('ເບິ່ງລາຍການອາຫານທີ່ມັກ'),
                onPressed: () {
                  Navigator.pushNamed(context, '/favorites');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),

            if (role == 'user') const SizedBox(height: 12),

            if (role == 'admin')
              ElevatedButton.icon(
                icon: const Icon(Icons.group),
                label: const Text('ຜູ້ໃຊ້ທັ້ງຫມົດ'),
                onPressed: () {
                  Navigator.pushNamed(context, '/user-list');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('ອອກຈາກລະບົບ'),
              onPressed: () => logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
