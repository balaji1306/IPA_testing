import 'package:flutter/material.dart';
import '../state/chit_store.dart';
import '../models/chit.dart';

/// Helper model (LOCAL – no old file touched)
class ChitPayItem {
  final Chit chit;
  final int amount;

  ChitPayItem({
    required this.chit,
    required this.amount,
  });
}

class MonthlyPaymentTab extends StatefulWidget {
  const MonthlyPaymentTab({super.key});

  @override
  State<MonthlyPaymentTab> createState() => _MonthlyPaymentTabState();
}

class _MonthlyPaymentTabState extends State<MonthlyPaymentTab> {
  DateTime selectedMonth =
  DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final chits = ChitStore.instance.chits;
    final personSplit = _personSplitForMonth(chits, selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _monthPicker(),

          const SizedBox(height: 16),

          if (personSplit.isEmpty)
            _emptyState()
          else ...[
            const Text(
              'Who pays this month',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            ...personSplit.entries.map((personEntry) {
              final personName = personEntry.key;
              final items = personEntry.value;

              final personTotal =
              items.fold<int>(0, (s, i) => s + i.amount);

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F2B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👤 PERSON HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          personName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '₹$personTotal',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.greenAccent,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const Divider(color: Colors.white24),

                    // 📄 CHIT BREAKDOWN
                    ...items.map((item) {
                      return Padding(
                        padding:
                        const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.chit.name,
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '₹${item.amount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ================= UI PARTS =================

  Widget _monthPicker() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatMonthYear(selectedMonth),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    selectedMonth = DateTime(
                      selectedMonth.year,
                      selectedMonth.month - 1,
                    );
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () {
                  setState(() {
                    selectedMonth = DateTime(
                      selectedMonth.year,
                      selectedMonth.month + 1,
                    );
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle,
              size: 42, color: Colors.greenAccent),
          SizedBox(height: 12),
          Text(
            'No payments this month',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            'Enjoy the break 🎉',
            style: TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }

  // ================= LOGIC =================

  /// PERSON → CHIT → AMOUNT
  Map<String, List<ChitPayItem>> _personSplitForMonth(
      List<Chit> chits,
      DateTime month,
      ) {
    final Map<String, List<ChitPayItem>> result = {};

    for (final chit in chits) {
      if (!_isPayMonth(chit, month)) continue;

      for (final entry in chit.entries) {
        final pay = chit.installmentAmount * entry.shareCount;

        result.putIfAbsent(entry.name, () => []);
        result[entry.name]!.add(
          ChitPayItem(chit: chit, amount: pay),
        );
      }
    }

    return result;
  }

  bool _isPayMonth(Chit chit, DateTime month) {
    final start = DateTime(chit.startYear, chit.startMonth);
    if (month.isBefore(start)) return false;

    final diff =
        (month.year - start.year) * 12 + (month.month - start.month);
    return diff % chit.frequency == 0;
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
