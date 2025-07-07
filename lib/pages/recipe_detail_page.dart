import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_recipe_page.dart';
import 'package:recipe_app/services/favorite_service.dart';
import 'package:recipe_app/services/auth_service.dart';

class RecipeDetailPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const RecipeDetailPage({super.key, required this.data});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  bool isFav = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final fav = await FavoriteService.isFavorite(widget.data['id']);
    setState(() {
      isFav = fav;
    });
  }

  Future<void> toggleFavorite() async {
    final newStatus = !isFav;
    await FavoriteService.toggleFavorite(widget.data['id'], newStatus);
    setState(() {
      isFav = newStatus;
    });
  }

  Future<void> deleteRecipe(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ຢືນຢັນການລືມ'),
        content: const Text('ເຈົ້າການລືມສູດອາຫານນີ້ ຫຼື ບໍ່?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ຍົກເລີກ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ລືມ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && widget.data['id'] != null) {
      try {
        await FirebaseFirestore.instance
            .collection('recipes')
            .doc(widget.data['id'])
            .delete();
        if (mounted) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ ລືມຂໍ້ມູນສໍາເລັດ'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ ເກີດຂໍ້ຜິດພາດໃນການລືບ'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null) return _noImageWidget();

    if (imageUrl.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _noImageWidget(),
        ),
      );
    }

    if (imageUrl.startsWith('data:image')) {
      try {
        final base64Str = imageUrl.split('base64,').last;
        Uint8List bytes = base64Decode(base64Str);
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            bytes,
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
          ),
        );
      } catch (_) {
        return _noImageWidget();
      }
    }

    return _noImageWidget();
  }

  Widget _noImageWidget() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.data['title'] ?? 'ບໍ່ມີຊື່';
    final description = widget.data['description'] ?? 'ບໍ່ມີລາຍລະອຽດ';
    final imageUrl = widget.data['image_url']?.toString();

    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: Text(
          title.length > 20 ? '${title.substring(0, 20)}...' : title,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            color: Colors.white,
            onPressed: toggleFavorite,
          ),
          if (AuthService.isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              color: Colors.white,
              onPressed: () {
                if (widget.data['id'] != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditRecipePage(
                        recipeId: widget.data['id'],
                        data: widget.data,
                      ),
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.white,
              onPressed: () => deleteRecipe(context),
            ),
          ]
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(imageUrl),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),
            const Divider(height: 30, thickness: 1.2),
            const Text(
              'ລາຍລະອຽດ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
