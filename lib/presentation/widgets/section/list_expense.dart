import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendly/presentation/riverpod/repository_expense.dart';
import 'package:spendly/presentation/shared/expenses.dart';

class ExpenseListWidget extends ConsumerStatefulWidget {
  const ExpenseListWidget({super.key});

  @override
  ConsumerState<ExpenseListWidget> createState() => _ExpenseListWidgetState();
}

class _ExpenseListWidgetState extends ConsumerState<ExpenseListWidget> {
  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final expenses = ref.watch(repositoryExpenseProvider);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ListTile(
            isThreeLine: true,
            title: Text(dummyExpenses[index].date),
            leading: const Icon(Icons.date_range, color: Colors.grey),
            contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            subtitle: Row(
              children: [
                Text(
                  expenses[index].title,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: width * 0.045,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const Spacer(),
                Text(
                  '\$${expenses[index].amount}',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: width * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.receipt_long, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }
}
