import 'package:flutter/material.dart';
import '../models/chit.dart';
import '../models/execution_log.dart';

class UpdateExecutionScreen extends StatefulWidget {
  final Chit chit;

  const UpdateExecutionScreen({
    super.key,
    required this.chit,
  });

  @override
  State<UpdateExecutionScreen> createState() =>
      _UpdateExecutionScreenState();
}

class _UpdateExecutionScreenState extends State<UpdateExecutionScreen> {
  int executedCount = 1;

  // ================= SAVE EXECUTION =================

  void _saveExecution() {
    final chit = widget.chit;

    final cycleIndex = chit.currentCycleIndex;
    final cycleDate = chit.cycleToDate(cycleIndex);

    // Prevent duplicate cycle execution
    final exists = chit.executionLogs.any((e) {
      final logCycle = chit.cycleIndex(e.year, e.month);
      return logCycle == cycleIndex;
    });

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Execution already recorded for this cycle'),
        ),
      );
      return;
    }

    chit.executionLogs.add(
      ExecutionLog(
        year: cycleDate.year,
        month: cycleDate.month,
        executedCount: executedCount,
      ),
    );

    Navigator.pop(context, true);
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final chit = widget.chit;
    final cycleIndex = chit.currentCycleIndex;
    final cycleDate = chit.cycleToDate(cycleIndex);

    return Scaffold(
      appBar: AppBar(title: const Text('Update Execution')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _contextCard(chit),

          const SizedBox(height: 20),

          _sectionTitle('Execution Period'),
          const SizedBox(height: 8),
          _pill(
            icon: Icons.calendar_month,
            text:
            'Cycle #${cycleIndex + 1} • ${_formatMonthYear(cycleDate)}',
          ),

          const SizedBox(height: 24),

          _sectionTitle('How many chits executed?'),
          const SizedBox(height: 12),
          Row(
            children: [
              _countButton(1),
              const SizedBox(width: 12),
              _countButton(2),
            ],
          ),

          const SizedBox(height: 28),

          _infoCard(
            'Execution period is auto-calculated using start month & frequency',
          ),

          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _saveExecution,
            child: const Text(
              'UPDATE EXECUTION',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= COMPONENTS =================

  Widget _contextCard(Chit chit) {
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
            '₹${chit.amount} • ${chit.totalMembers} Members',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            'Every ${chit.frequency} month(s)',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _progress(
                'Executed',
                '${chit.totalExecutions} / ${chit.totalMembers}',
                Colors.orangeAccent,
              ),
              _progress(
                'Remaining',
                '${chit.remainingExecutions}',
                Colors.lightBlueAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _progress(String label, String value, Color color) {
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white70,
      ),
    );
  }

  Widget _pill({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _countButton(int value) {
    final selected = executedCount == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => executedCount = value),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: selected
                ? Colors.greenAccent.withOpacity(0.15)
                : const Color(0xFF1A1F2B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
              selected ? Colors.greenAccent : Colors.transparent,
            ),
          ),
          child: Center(
            child: Text(
              '$value',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color:
                selected ? Colors.greenAccent : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoCard(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
          ),
        ],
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
