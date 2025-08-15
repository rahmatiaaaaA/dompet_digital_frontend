import 'dart:convert';

import 'package:dompet_digital/models/transaction_model.dart';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';

class ApiService {
  final String baseUrl = "http://localhost/dompet-digital-api/public/api";

  Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);

        return jsonData.map((item) => Category.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data kategori');
      }
    } catch (e) {
      throw Exception('Terjadi error: $e');
    }
  }

  Future<bool> addTransaction(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/transactions'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(data),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        print('Gagal menambahkan transaksi: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Terjadi error: $e');
      return false;
    }
  }

  Future<List<Transaction>> getTransactions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/transactions'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((item) => Transaction.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data transaksi');
      }
    } catch (e) {
      throw Exception('Terjadi error: $e');
    }
  }

  Future<bool> addCategory(Map<String, String> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      body: data,
    );
    return response.statusCode == 201;
  }

  Future<bool> updateCategory(int id, Map<String, String> data) async {
    // 1. Tambahkan _method spoofing untuk memberitahu CI4 ini adalah request PUT
    final Map<String, String> body = {...data, '_method': 'PUT'};

    // 2. Gunakan http.post, bukan http.put
    final response = await http.post(
      Uri.parse('$baseUrl/categories/$id'),
      body: body,
    );

    // CodeIgniter akan merespons dengan 200 OK untuk update
    return response.statusCode == 200;
  }

  Future<bool> deleteCategory(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/categories/$id'));
    return response.statusCode == 200;
  }
}
