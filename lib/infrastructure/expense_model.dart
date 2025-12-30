import 'dart:io';

import 'package:spendly/domains/expense_entity.dart';

class ExpenseModel extends ExpenseEntity {
  ExpenseModel({
    required super.image,
    required super.title,
    required super.category,
    required super.amount,
    required super.description,
    required super.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'image': image?.path,
      'title': title,
      'category': category,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      image: File(map['image']),
      title: map['title'],
      category: map['category'],
      amount: map['amount'],
      description: map['description'],
      date: DateTime.parse(map['date']),
    );
  }

  ExpenseModel copyWith({
    File? image,
    String? title,
    String? category,
    double? amount,
    String? description,
    DateTime? date,
  }) {
    return ExpenseModel(
      image: image ?? this.image,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }

  ExpenseModel clear() {
    return copyWith(
      image: null,
      title: '',
      category: '',
      amount: 0.0,
      description: '',
      date: DateTime.now(),
    );
  }
}
