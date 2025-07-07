import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recipe_app/services/favorite_service.dart';
import 'package:recipe_app/pages/recipe_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  Widget _buildRecipeImage(String? imageUrl) {
    if (imageUrl == null) return _noImageWidget();

    if (imageUrl.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _noImageWidget(),
        ),
      );
    }

    if (imageUrl.startsWith('data:image')) {
      try {
        final base64Str = imageUrl.split('base64,').last;
        Uint8List bytes = base64Decode(base64Str);
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(bytes, width: 60, height: 60, fit: BoxFit.cover),
        );
      } catch (e) {
        return _noImageWidget();
      }
    }

    return _noImageWidget();
  }

  Widget _noImageWidget() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.image_not_supported,
        size: 32,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allRecipes = FirebaseFirestore.instance.collection('recipes');

    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: const Text(
          'ສູດອາຫານທີ່ມັກ',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<String>>(
        stream: FavoriteService.getFavoriteRecipeIds(),
        builder: (context, favSnapshot) {
          if (!favSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final favIds = favSnapshot.data!;
          if (favIds.isEmpty) {
            return const Center(child: Text('ຍັງບໍ່ມີລາຍການອາຫານທີ່ມັກ'));
          }

          return StreamBuilder<QuerySnapshot>(
            stream: allRecipes.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs =
                  snapshot.data!.docs
                      .where((doc) => favIds.contains(doc.id))
                      .toList();

              if (docs.isEmpty) {
                return const Center(child: Text('ຍັງບໍ່ມີລາຍການອາຫານທີ່ມັກ'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;

                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: _buildRecipeImage(data['image_url']?.toString()),
                      title: Text(
                        data['title'] ?? 'ບໍ່ມີຊື່',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => RecipeDetailPage(
                                  data: {'id': doc.id, ...data},
                                ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
