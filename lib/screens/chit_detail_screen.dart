import 'package:flutter/material.dart';
import '../models/chit.dart';
import 'update_execution_screen.dart';
import 'execution_history_screen.dart';

class ChitDetailScreen extends StatefulWidget {
  final Chit chit;

  const ChitDetailScreen({
    super.key,
    required this.chit,
  });

  @override
  State<ChitDetailScreen> createState() => _ChitDetailScreenState();
}

class _ChitDetailScreenState extends State<ChitDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final chit = widget.chit;

    final executed = chit.totalExecutions;
    final remaining = chit.remainingExecutions;
    final entries = chit.entries;

    final profit = chit.singleChitProfit;
    final profitPercent =
    chit.amount == 0 ? 0.0 : (profit / chit.amount) * 100;

    // ✅ CORRECT TOTAL PAID (execution-based)
    final totalPaid = chit.totalPaid;


    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(title: Text(chit.name)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _heroCard(
              chit: chit,
              executed: executed,
              remaining: remaining,
              profit: profit,
              percent: profitPercent,
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.update),
                    label: const Text('Update Execution'),
                    onPressed: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UpdateExecutionScreen(chit: chit),
                        ),
                      );
                      if (updated == true) setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.history),
                    label: const Text('Execution History'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ExecutionHistoryScreen(chit: chit),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                _metricCard('Total Paid', '₹$totalPaid'),
                const SizedBox(width: 12),
                _metricCard(
                  'Single Chit Profit',
                  '₹$profit',
                  green: profit > 0,
                ),
              ],
            ),

            const SizedBox(height: 16),
            _estimatedEndCard(chit),

            const SizedBox(height: 24),

            const Text(
              'My Entries',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            ...entries.map((e) {
              final entryProfit = e.profit(chit);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F2B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${e.shareCount} Entry • Pays every ${chit.frequency} month(s)',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '₹$entryProfit Earned Profit',
                      style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ================= UI =================

  Widget _heroCard({
    required Chit chit,
    required int executed,
    required int remaining,
    required int profit,
    required double percent,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chit.name,
            style:
            const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${chit.amount} • ${chit.totalMembers} Members • '
                'Every ${chit.frequency} month(s)',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _progressMetric(
                'Executed',
                '$executed / ${chit.totalMembers}',
                Colors.orangeAccent,
              ),
              _progressMetric(
                'Remaining',
                '$remaining',
                Colors.lightBlueAccent,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Earned Profit',
            style: const TextStyle(color: Colors.white60),
          ),
          Text(
            '₹$profit (${percent.toStringAsFixed(1)}%)',
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _estimatedEndCard(Chit chit) {
    final endDate = chit.estimatedEndDate;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month, color: Colors.white70),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Estimated End',
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const SizedBox(height: 4),
              Text(
                endDate == null
                    ? 'Not enough data'
                    : _formatMonthYear(endDate),
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _progressMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
            const TextStyle(fontSize: 12, color: Colors.white60)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _metricCard(String label, String value, {bool green = false}) {
    return Expanded(
      child: Container(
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
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: green ? Colors.greenAccent : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
