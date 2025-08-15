// lib/models/category_model.dart

import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final String categoryName;
  final String type;
  final int transactionCount; // <-- TAMBAHKAN INI

  const Category({
    required this.id,
    required this.categoryName,
    required this.type,
    required this.transactionCount, // <-- TAMBAHKAN INI
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.parse(json['id']),
      categoryName: json['category_name'],
      type: json['type'],
      transactionCount: int.parse(
        json['transaction_count'],
      ), // <-- TAMBAHKAN INI
    );
  }

  @override
  List<Object?> get props => [id];
}
