import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendly/presentation/riverpod/repository_expense.dart';

class TotalExpenseWidget extends ConsumerWidget {
  const TotalExpenseWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double width = MediaQuery.of(context).size.width;
    final totalAmount = ref.watch(totalAmountProvider);
    return Container(
      width: double.infinity,
      height: 110,
      padding: EdgeInsets.all(width * 0.02),
      margin: EdgeInsets.symmetric(horizontal: width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(300),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics:
                  const NeverScrollableScrollPhysics(), // Desactiva el scroll
              children: [
                _buildIconText(
                  Icons.money,
                  'Total Expense',
                  Colors.orange,
                  width,
                ),
                SizedBox(width: width * 0.06),
                _buildIconText(Icons.pending, 'Pending', Colors.orange, width),
                SizedBox(width: width * 0.06),
                _buildIconText(
                  Icons.check_circle,
                  'Completed',
                  Colors.greenAccent,
                  width,
                ),
              ],
            ),
          ),

          const Divider(),

          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildAmountText('\$$totalAmount', width * 0.055, width),
                SizedBox(width: width * 0.1),
                _buildAmountText('\$234.56', width * 0.045, width),
                SizedBox(width: width * 0.1),
                _buildAmountText('\$1000.00', width * 0.045, width),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconText(IconData icon, String text, Color color, double width) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: width * 0.04, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: width * 0.037,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountText(String amount, double fontSize, double width) {
    return Text(
      amount,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }
}
