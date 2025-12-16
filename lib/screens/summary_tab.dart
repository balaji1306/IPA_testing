import 'package:flutter/material.dart';
import '../state/chit_store.dart';
import '../models/chit.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final chits = ChitStore.instance.chits;

    final totalChitValue =
    chits.fold<int>(0, (s, c) => s + c.amount);

    final totalPaid =
    chits.fold<int>(0, (s, c) => s + c.totalPaid);

    final totalProfit =
    chits.fold<int>(0, (s, c) => s + c.singleChitProfit);

    final activeCount =
        chits.where((c) => c.remainingExecutions > 0).length;

    final completedCount =
        chits.where((c) => c.remainingExecutions == 0).length;

    final totalEntries = chits.fold<int>(
      0,
          (s, c) => s + c.entries.fold<int>(0, (x, e) => x + e.shareCount),
    );

    // This month payment
    final now = DateTime.now();
    final thisMonthPay = _monthPay(chits, now);

    return Scaffold(
      appBar: AppBar(title: const Text('Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== TOTAL CHIT VALUE =====
          _bigStat(
            title: 'TOTAL CHIT VALUE',
            value: totalChitValue,
            subtitle: 'Across ${chits.length} chits',
          ),

          const SizedBox(height: 20),

          // ===== PAID / PROFIT =====
          Row(
            children: [
              Expanded(
                child: _statCard(
                  label: 'TOTAL PAID',
                  value: totalPaid,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  label: 'TOTAL PROFIT',
                  value: totalProfit,
                  green: totalProfit > 0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ===== STATUS STRIP =====
          _statusStrip(
            active: activeCount,
            completed: completedCount,
            entries: totalEntries,
          ),

          const SizedBox(height: 24),

          // ===== THIS MONTH =====
          _highlightCard(
            title: 'THIS MONTH',
            value: thisMonthPay,
            subtitle: 'Amount you need to pay',
          ),

          const SizedBox(height: 24),

          // ===== UPCOMING INSIGHT =====
          _infoCard(
            icon: Icons.trending_up,
            title: 'Looking Ahead',
            text:
            'Track upcoming months in the Pay tab to avoid surprises.',
          ),
        ],
      ),
    );
  }

  // ================= UI WIDGETS =================

  Widget _bigStat({
    required String title,
    required int value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 8),
          Text(
            '₹${_fmt(value)}',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required int value,
    bool green = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
              const TextStyle(fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 6),
          Text(
            '₹${_fmt(value)}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: green ? Colors.greenAccent : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusStrip({
    required int active,
    required int completed,
    required int entries,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stripItem('Active', active),
          _stripItem('Completed', completed),
          _stripItem('Entries', entries),
        ],
      ),
    );
  }

  Widget _stripItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label,
            style:
            const TextStyle(fontSize: 12, color: Colors.white60)),
      ],
    );
  }

  Widget _highlightCard({
    required String title,
    required int value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            '₹${_fmt(value)}',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(text,
                    style:
                    const TextStyle(color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= LOGIC =================

  int _monthPay(List<Chit> chits, DateTime month) {
    int total = 0;
    for (final chit in chits) {
      final start =
      DateTime(chit.startYear, chit.startMonth);
      if (month.isBefore(start)) continue;

      final diff =
          (month.year - start.year) * 12 +
              (month.month - start.month);

      if (diff % chit.frequency != 0) continue;

      total += chit.installmentAmount *
          chit.entries.fold<int>(
              0, (s, e) => s + e.shareCount);
    }
    return total;
  }

  String _fmt(int v) {
    final s = v.toString();
    final b = StringBuffer();
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      b.write(s[i]);
      c++;
      if (c == 3 && i != 0) {
        b.write(',');
        c = 0;
      }
    }
    return b.toString().split('').reversed.join();
  }
}
