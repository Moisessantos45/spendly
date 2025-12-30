import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendly/presentation/riverpod/menu.dart';
import 'package:spendly/presentation/screens/expense.dart';
import 'package:spendly/presentation/screens/inbox.dart';
import 'package:spendly/presentation/screens/profile.dart';
import 'package:spendly/presentation/widgets/list_status.dart';
import 'package:spendly/presentation/widgets/section/list_expense.dart';
import 'package:spendly/presentation/widgets/shared/button_acction.dart';
import 'package:spendly/presentation/widgets/total_expnese.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final menuPosition = ref.watch(selectedMenuIndexProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFfff9e9),
      appBar: AppBar(
        title: const Text(
          'Spendly',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFFfff9e9),
        foregroundColor: Colors.black,
        surfaceTintColor: const Color(0xFFfff9e9),
        elevation: 0,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Card superior
                TotalExpenseWidget(),
                SizedBox(height: width * 0.05),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(width * 0.04),
                    decoration: BoxDecoration(color: Colors.white),
                    child: Column(
                      children: [
                        StatusListWidget(),
                        SizedBox(height: width * 0.04),
                        Expanded(child: ExpenseListWidget()),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              bottom: 26,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: ActionButtonWidget(
                    title: 'Add Expense',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ExpenseScreen(),
                        ),
                      );
                    },
                    color: const Color(0xFFfebd00),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedItemColor: const Color(0xFFfebd00),
        unselectedItemColor: Colors.grey.shade600,
        currentIndex: menuPosition,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.inbox), label: 'Inbox'),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.beach_access),
          //   label: 'Time Off',
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
        onTap: (value) {
          if (value == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (value == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InboxScreen()),
            );
          } else if (value == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }
}
