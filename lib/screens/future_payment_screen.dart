import 'package:flutter/material.dart';
import '../state/chit_store.dart';
import '../models/chit.dart';
import '../models/chit_entry.dart';

class FuturePaymentScreen extends StatefulWidget {
  const FuturePaymentScreen({super.key});

  @override
  State<FuturePaymentScreen> createState() => _FuturePaymentScreenState();
}

class _FuturePaymentScreenState extends State<FuturePaymentScreen> {
  int monthsAhead = 6;

  @override
  Widget build(BuildContext context) {
    final chits = ChitStore.instance.chits;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Future Payments')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _rangeSelector(),

          const SizedBox(height: 16),

          ...List.generate(monthsAhead, (i) {
            final date = DateTime(now.year, now.month + i, 1);
            return _monthCard(date, chits);
          }),
        ],
      ),
    );
  }

  // ================= LOGIC =================

  bool _isPayMonth(Chit chit, DateTime date) {
    final start = DateTime(chit.startYear, chit.startMonth, 1);
    final target = DateTime(date.year, date.month, 1);

    if (target.isBefore(start)) return false;

    final diffMonths =
        (target.year - start.year) * 12 +
            (target.month - start.month);

    return diffMonths % chit.frequency == 0;
  }


  // ================= UI =================

  Widget _rangeSelector() {
    return Row(
      children: [
        _rangeChip(1),
        const SizedBox(width: 8),
        _rangeChip(3),
        const SizedBox(width: 8),
        _rangeChip(6),
      ],
    );
  }

  Widget _rangeChip(int value) {
    final selected = monthsAhead == value;
    return ChoiceChip(
      label: Text('$value months'),
      selected: selected,
      onSelected: (_) => setState(() => monthsAhead = value),
    );
  }

  Widget _monthCard(DateTime date, List<Chit> chits) {
    final payChits = chits.where((c) => _isPayMonth(c, date)).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _monthYear(date),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          if (payChits.isEmpty)
            const Text(
              'No payments',
              style: TextStyle(color: Colors.white60),
            )
          else
            ...payChits.map((chit) {
              int total = 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chit.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),

                  ...chit.entries.map((e) {
                    final pay =
                        chit.installmentAmount * e.shareCount;
                    total += pay;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.name),
                        Text(
                          '₹$pay',
                          style: const TextStyle(
                              color: Colors.greenAccent),
                        ),
                      ],
                    );
                  }),

                  const Divider(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Total ₹$total',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }

  String _monthYear(DateTime d) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}
