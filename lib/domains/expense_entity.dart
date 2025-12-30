import 'dart:io';

class ExpenseEntity {
  final File? image;
  final String title;
  final String category;
  final double amount;
  final String description;
  final DateTime date;

  ExpenseEntity({
    required this.image,
    required this.title,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
  });
}
