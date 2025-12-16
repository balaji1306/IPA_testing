import 'package:flutter/material.dart';
import 'screens/chits_tab.dart';
import 'screens/summary_tab.dart';
import 'state/chit_store.dart';
import 'models/chit.dart';
import 'models/chit_entry.dart';
import 'screens/monthly_payment_tab.dart';


void main() {
  // ✅ Seed one village chit
  final chit = Chit(
    name: 'Village Chit',
    amount: 200000,
    totalMembers: 20,
    frequency: 3,
    startMonth: 1, // Jan
    startYear: 2023,
  );

  // ✅ Add chit to store
  ChitStore.instance.chits.add(chit);

  // ✅ Entries (ownership only, profit multiplied later)
  chit.entries.addAll([
    ChitEntry(
      name: 'Balaji',
      shareCount: 1,
      receivedAmount: chit.amount,
    ),
    ChitEntry(
      name: 'Mother',
      shareCount: 1,
      receivedAmount: chit.amount,
    ),
  ]);

  runApp(const ChitApp());
}

class ChitApp extends StatelessWidget {
  const ChitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F1218),
        cardColor: const Color(0xFF1A1F2B),
        primaryColor: const Color(0xFF1A73E8),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _tabs = const [
    ChitsTab(),
    MonthlyPaymentTab(),
    SummaryTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Chits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payments),
            label: 'Pay',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Summary',
          ),
        ],
      ),
    );
  }
}
