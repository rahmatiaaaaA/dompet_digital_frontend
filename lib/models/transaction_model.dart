// lib/models/transaction_model.dart

class Transaction {
  final int id;
  final int amount;
  final String description;
  final String transactionDate;
  final String categoryName;
  final String type; // 'Pemasukan' atau 'Pengeluaran'

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.transactionDate,
    required this.categoryName,
    required this.type,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: int.parse(json['id']),
      amount: int.parse(json['amount']),
      description: json['description'],
      transactionDate: json['transaction_date'],
      categoryName: json['category_name'],
      type: json['type'],
    );
  }
}
