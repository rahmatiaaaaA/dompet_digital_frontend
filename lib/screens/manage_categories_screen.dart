// lib/screens/manage_categories_screen.dart

import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/category_model.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Category>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _refreshCategories();
  }

  void _refreshCategories() {
    setState(() {
      _futureCategories = apiService.getCategories();
    });
  }

  void _showCategoryDialog({Category? category}) {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController(text: category?.categoryName);
    String _selectedType = category?.type ?? 'Pengeluaran';

    showDialog(
      context: context,
      builder: (context) {
        // Gunakan StatefulWidgetBuilder agar state dropdown bisa diupdate di dalam dialog
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                category == null ? 'Tambah Kategori' : 'Edit Kategori',
              ),
              content: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kategori',
                      ),
                      validator:
                          (value) =>
                              value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      items:
                          ['Pengeluaran', 'Pemasukan']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          // Update state di dalam dialog
                          setDialogState(() {
                            _selectedType = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Tipe'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final data = {
                        'category_name': _nameController.text,
                        'type': _selectedType,
                      };
                      bool success;
                      if (category == null) {
                        success = await apiService.addCategory(data);
                      } else {
                        success = await apiService.updateCategory(
                          category.id,
                          data,
                        );
                      }

                      // PENANGANAN ERROR DITAMBAHKAN DI SINI
                      if (mounted) {
                        // Cek apakah widget masih ada di tree
                        if (success) {
                          Navigator.pop(context);
                          _refreshCategories();
                        } else {
                          // Tampilkan pesan error jika gagal
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Gagal menyimpan perubahan, Kategori yang memiliki catatan transaksi tidak dapat diedit.',
                              ),
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteCategory(int id) async {
    bool? confirm = await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Konfirmasi Hapus'),
            content: const Text(
              'Apakah Anda yakin ingin menghapus kategori ini?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Tidak'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ya'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      bool success = await apiService.deleteCategory(id);
      if (mounted) {
        if (success) {
          _refreshCategories();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Gagal menghapus. Pastikan tidak ada transaksi terkait.',
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: FutureBuilder<List<Category>>(
        future: _futureCategories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada kategori.'));
          }

          final categories = snapshot.data!;
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return ListTile(
                title: Text(category.categoryName),
                subtitle: Text(category.type),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showCategoryDialog(category: category),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteCategory(category.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
