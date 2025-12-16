import 'package:flutter/material.dart';
import '../models/chit.dart';

class ExecutionHistoryScreen extends StatelessWidget {
  final Chit chit;

  const ExecutionHistoryScreen({
    super.key,
    required this.chit,
  });

  @override
  Widget build(BuildContext context) {
    final logs = chit.executionLogs.reversed.toList();

    final totalExecutions =
    chit.executionLogs.fold<int>(0, (s, e) => s + e.executedCount);
    final monthsPassed = chit.executionLogs.length;
    final savedInstallments = totalExecutions - monthsPassed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Execution History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== CONTEXT CARD =====
          _contextCard(),

          const SizedBox(height: 16),

          // ===== SUMMARY STRIP =====
          _summaryStrip(
            totalExecutions: totalExecutions,
            monthsPassed: monthsPassed,
            saved: savedInstallments,
          ),

          const SizedBox(height: 24),

          // ===== TIMELINE =====
          const Text(
            'Timeline',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          if (logs.isEmpty)
            _emptyState()
          else
            ...logs.map(_executionCard).toList(),

          const SizedBox(height: 100),
        ],
      ),

      // ===== BOTTOM ACTION =====
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.update),
            label: const Text(
              'Update Execution',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              Navigator.pop(context); // go back to detail screen
            },
          ),
        ),
      ),
    );
  }

  // ================= UI PARTS =================

  Widget _contextCard() {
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
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${chit.amount} • ${chit.totalMembers} Members • '
                'Every ${chit.frequency} month(s)',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _summaryStrip({
    required int totalExecutions,
    required int monthsPassed,
    required int saved,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('Executions', totalExecutions.toString()),
          _summaryItem('Months', monthsPassed.toString()),
          _summaryItem(
            'Saved',
            saved.toString(),
            highlight: saved > 0,
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value,
      {bool highlight = false}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: highlight ? Colors.greenAccent : Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _executionCard(log) {
    final isDouble = log.executedCount > 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
        border: isDouble
            ? Border.all(color: Colors.greenAccent.withOpacity(0.6))
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Month
          Text(
            '${_monthName(log.month)} ${log.year}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          // Execution Count
          Row(
            children: [
              Text(
                '${log.executedCount} '
                    'Execution${log.executedCount > 1 ? 's' : ''}',
                style: TextStyle(
                  color: isDouble
                      ? Colors.greenAccent
                      : Colors.white70,
                  fontWeight:
                  isDouble ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (isDouble) ...[
                const SizedBox(width: 6),
                const Icon(Icons.star,
                    size: 16, color: Colors.greenAccent),
              ],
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
      child: Column(
        children: const [
          Icon(Icons.history, size: 40, color: Colors.white54),
          SizedBox(height: 12),
          Text(
            'No execution history yet',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            'Add executions to start tracking\ninstallment savings accurately.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
