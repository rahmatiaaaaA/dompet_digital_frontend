// lib/screens/add_transaction_screen.dart

import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/category_model.dart';
import 'package:intl/intl.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final ApiService apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // State untuk menampung data form
  Category? _selectedCategory;
  List<Category> _categories = [];
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  // Fungsi untuk mengambil data kategori dari API
  Future<void> _loadCategories() async {
    try {
      List<Category> categories = await apiService.getCategories();
      setState(() {
        _categories = categories;
      });
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat kategori: $e')));
    }
  }

  // Fungsi untuk submit data ke API
  Future<void> _submitData() async {
    if (_formKey.currentState!.validate()) {
      try {
        bool success = await apiService.addTransaction({
          'category_id': _selectedCategory!.id.toString(),
          'amount': _amountController.text,
          'description': _descriptionController.text,
          'transaction_date': _dateController.text,
        });

        if (success) {
          // ignore: use_build_context_synchronously
          Navigator.of(context).pop(true); // Kirim 'true' jika sukses
        } else {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menyimpan transaksi')),
          );
        }
      } catch (e) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Terjadi error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi Baru')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Dropdown untuk Kategori
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                hint: const Text('Pilih Kategori'),
                items:
                    _categories.map((Category category) {
                      return DropdownMenuItem<Category>(
                        value: category,
                        child: Text(category.categoryName),
                      );
                    }).toList(),
                onChanged: (Category? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator:
                    (value) =>
                        value == null ? 'Kategori tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              // Input untuk Jumlah Uang
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Jumlah Uang'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Input untuk Deskripsi
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Input untuk Tanggal
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: 'Tanggal'),
                readOnly: true, // Agar tidak bisa di-edit manual
                onTap: () async {
                  // Logika untuk menampilkan date picker (bisa ditambahkan nanti)
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submitData,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
