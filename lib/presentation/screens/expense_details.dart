import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendly/presentation/riverpod/expense_form_controller.dart';
import 'package:spendly/presentation/riverpod/repository_expense.dart';
import 'package:spendly/presentation/screens/home.dart';
import 'package:spendly/presentation/widgets/shared/button_acction.dart';

class ExpenseDetailsScreen extends ConsumerStatefulWidget {
  const ExpenseDetailsScreen({super.key});

  @override
  ConsumerState<ExpenseDetailsScreen> createState() =>
      _ExpenseDetailsScreenState();
}

class _ExpenseDetailsScreenState extends ConsumerState<ExpenseDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final expense = ref.watch(expenseProvider);

    void navigateToHome() {
      final expenseController = ref.read(
        expenseFormControllerProvider.notifier,
      );

      final repositoryExpense = ref.read(expenseNotifierProvider.notifier);

      repositoryExpense.addExpense(ref.read(expenseFormControllerProvider));
      expenseController.clear();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Expense Details'),
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: width * 0.3,
              color: Color(0xFFfebd00),
            ),
            Text(
              'Expense Details',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: width * 0.05),
            Text(
              "Your purchase was successful!",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: width * 0.05),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(width * 0.02),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey),
              ),
              child: Column(
                children: [
                  _buildListItem(
                    icon: Icons.shopping_cart,
                    title: "Expenses for",
                    subtitle: expense.title,
                    hasBottomBorder: true,
                  ),
                  _buildListItem(
                    icon: Icons.attach_money,
                    title: "Total Amount",
                    subtitle: '\$${expense.amount.toStringAsFixed(2)}',
                    hasBottomBorder: true,
                  ),
                  _buildListItem(
                    icon: Icons.calendar_today,
                    title: "Transaction Date",
                    subtitle:
                        "${expense.date.day}/${expense.date.month}/${expense.date.year}",
                    hasBottomBorder: false,
                  ),
                ],
              ),
            ),
            SizedBox(height: width * 0.05),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        padding: EdgeInsets.all(width * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(50),
              spreadRadius: 1,
              blurRadius: 1,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ActionButtonWidget(
          title: "Close",
          onPressed: navigateToHome,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildListItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool hasBottomBorder,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: hasBottomBorder
            ? Border(bottom: BorderSide(color: Colors.grey))
            : null,
      ),
      child: ListTile(
        isThreeLine: true,
        title: Text(title),
        leading: Icon(icon, color: Colors.grey),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
    );
  }
}
