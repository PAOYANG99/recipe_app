import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditRecipePage extends StatefulWidget {
  final String? recipeId;
  final Map<String, dynamic>? data;

  const EditRecipePage({super.key, this.recipeId, this.data});

  @override
  State<EditRecipePage> createState() => _EditRecipePageState();
}

class _EditRecipePageState extends State<EditRecipePage> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  String description = '';
  String? _imageUrl;
  Uint8List? _imageBytes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      title = widget.data!['title'] ?? '';
      description = widget.data!['description'] ?? '';
      _imageUrl = widget.data!['image_url'];
      _processImage(_imageUrl);
    }
  }

  void _processImage(String? url) {
    if (url != null && url.startsWith('data:image')) {
      try {
        final base64Data = url.split('base64,').last;
        _imageBytes = base64Decode(base64Data);
      } catch (e) {
        print('Error decoding base64 image: $e');
      }
    } else {
      _imageBytes = null;
    }
  }

  bool isValidImageUrl(String? url) {
    return url != null &&
        url.startsWith('http') &&
        (url.endsWith('.jpg') || url.endsWith('.jpeg') || url.endsWith('.png'));
  }

  Widget buildImagePreview() {
    if (_imageBytes != null) {
      return Image.memory(_imageBytes!, fit: BoxFit.cover);
    } else if (isValidImageUrl(_imageUrl)) {
      return Image.network(
        _imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Center(child: Text('ສະແດງຮູບພາບບໍ່ໄດ້')),
      );
    } else {
      return const Center(child: Text('ໃສ່ລິ້ງຮູບພາບ'));
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final dataToSave = {
      'title': title.trim(),
      'description': description.trim(),
      'image_url': _imageUrl?.trim() ?? '',
      'updated_at': FieldValue.serverTimestamp(),
    };

    try {
      if (widget.recipeId != null) {
        await FirebaseFirestore.instance
            .collection('recipes')
            .doc(widget.recipeId)
            .update(dataToSave);
      } else {
        dataToSave['created_at'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('recipes').add(dataToSave);
      }

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ ບັນທຶກສຳເລັດ'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      print('Save recipe error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ ບັນທຶກບໍ່ສຳເລັດ'), backgroundColor: Colors.redAccent),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: Text(
          widget.recipeId != null ? 'ແກ້ໄຂສູດອາຫານ' : 'ເພີ່ມສູດອາຫານ',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // รูปตัวอย่าง
                      Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: buildImagePreview(),
                      ),
                      const SizedBox(height: 20),

                      // ชื่อสูตรอาหาร
                      TextFormField(
                        initialValue: title,
                        decoration: _inputDecoration('ຊື່ສູດອາຫານ'),
                        validator: (value) =>
                            (value == null || value.isEmpty)
                                ? 'ກະລຸນາປ້ອນຊື່ສູດອາຫານ'
                                : null,
                        onChanged: (value) => title = value,
                      ),
                      const SizedBox(height: 20),

                      // คำอธิบาย
                      TextFormField(
                        initialValue: description,
                        maxLines: 3,
                        decoration: _inputDecoration('ລາຍລະອຽດ'),
                        onChanged: (value) => description = value,
                      ),
                      const SizedBox(height: 20),

                      // ลิงก์ภาพหรือ base64
                      TextFormField(
                        initialValue: _imageUrl,
                        decoration: _inputDecoration('ໃສ່ລິ້ງຮູບພາບ'),
                        onChanged: (value) => setState(() {
                          _imageUrl = value.trim();
                          _processImage(_imageUrl);
                        }),
                      ),
                      const SizedBox(height: 30),

                      // ปุ่มบันทึก
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          onPressed: _isLoading ? null : _saveRecipe,
                          label: const Text('ບັນທຶກ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
