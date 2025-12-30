import 'package:riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:spendly/infrastructure/expense_model.dart';

final expenseNotifierProvider =
    StateNotifierProvider<ExpenseNotifier, List<ExpenseModel>>((ref) {
      return ExpenseNotifier();
    });

class ExpenseNotifier extends StateNotifier<List<ExpenseModel>> {
  ExpenseNotifier() : super([]);

  void addExpense(ExpenseModel expense) {
    state = [...state, expense];
  }

  void clear() {
    state = [];
  }
}

final repositoryExpenseProvider = Provider<List<ExpenseModel>>((ref) {
  return ref.watch(expenseNotifierProvider);
});

final totalAmountProvider = Provider<double>((ref) {
  final expense = ref.watch(repositoryExpenseProvider);
  return expense.fold(0.0, (sum, item) => sum + item.amount);
});
