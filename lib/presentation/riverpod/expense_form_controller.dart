import 'dart:io';
import 'package:riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:spendly/infrastructure/expense_model.dart';

class ExpenseFormController extends StateNotifier<ExpenseModel> {
  ExpenseFormController()
    : super(
        ExpenseModel(
          image: null,
          title: '',
          category: '',
          amount: 0.0,
          description: '',
          date: DateTime.now(),
        ),
      );

  void setImage(File? image) {
    state = state.copyWith(image: image);
  }

  void setTitle(String title) {
    state = state.copyWith(title: title);
  }

  void setCategory(String category) {
    state = state.copyWith(category: category);
  }

  void setAmount(double amount) {
    state = state.copyWith(amount: amount);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  void setDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void clear() {
    state = state.clear();
  }
}

final expenseFormControllerProvider =
    StateNotifierProvider<ExpenseFormController, ExpenseModel>(
      (ref) => ExpenseFormController(),
    );

final expenseProvider = Provider<ExpenseModel>((ref) {
  return ref.watch(expenseFormControllerProvider);
});
