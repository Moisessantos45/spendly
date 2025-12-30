class Expenses {
  final String id;
  final String title;
  final String amount;
  final String date;

  Expenses({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });
}

final List<Expenses> dummyExpenses = [
  Expenses(id: 'e1', title: 'Groceries', amount: '50.00', date: '2024-06-01'),
  Expenses(
    id: 'e2',
    title: 'Electricity Bill',
    amount: '75.00',
    date: '2024-06-03',
  ),
  Expenses(
    id: 'e3',
    title: 'Internet Subscription',
    amount: '40.00',
    date: '2024-06-05',
  ),
  Expenses(id: 'e4', title: 'Dining Out', amount: '30.00', date: '2024-06-07'),
  Expenses(id: 'e5', title: 'Fuel', amount: '60.00', date: '2024-06-09'),
  Expenses(
    id: 'e6',
    title: 'Gym Membership',
    amount: '25.00',
    date: '2024-06-11',
  ),
  Expenses(
    id: 'e7',
    title: 'Movie Tickets',
    amount: '15.00',
    date: '2024-06-13',
  ),
  Expenses(id: 'e8', title: 'Books', amount: '20.00', date: '2024-06-15'),
  Expenses(id: 'e9', title: 'Clothing', amount: '80.00', date: '2024-06-17'),
];

// febd00 amarillo
// fff9e9 amarillo claro
// 01b901 verde
