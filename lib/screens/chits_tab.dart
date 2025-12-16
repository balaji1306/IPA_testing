import 'package:flutter/material.dart';
import '../state/chit_store.dart';
import '../models/chit.dart';
import 'chit_detail_screen.dart';
import 'create_chit_screen.dart';

class ChitsTab extends StatefulWidget {
  const ChitsTab({super.key});

  @override
  State<ChitsTab> createState() => _ChitsTabState();
}

class _ChitsTabState extends State<ChitsTab> {
  int _selectedIndex = 0; // 0 = Active, 1 = Completed

  @override
  Widget build(BuildContext context) {
    final allChits = ChitStore.instance.chits;

    final activeChits =
    allChits.where((c) => c.remainingExecutions > 0).toList();

    final completedChits =
    allChits.where((c) => c.remainingExecutions == 0).toList();

    final visibleChits =
    _selectedIndex == 0 ? activeChits : completedChits;

    return Scaffold(
      appBar: AppBar(title: const Text('My Chits')),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateChitScreen(),
            ),
          );
          if (created == true) setState(() {});
        },
      ),

      body: allChits.isEmpty
          ? const Center(
        child: Text(
          'No chits yet.\nTap + to create one',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60),
        ),
      )
          : Column(
        children: [

          const SizedBox(height: 12),

          // ===== ACTIVE / COMPLETED TOGGLE =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),

            child: ToggleButtons(
              isSelected: [
                _selectedIndex == 0,
                _selectedIndex == 1,
              ],
              onPressed: (i) {
                setState(() => _selectedIndex = i);
              },
              borderRadius: BorderRadius.circular(14),
              selectedColor: Colors.black,
              fillColor: Colors.greenAccent,
              color: Colors.white70,
              constraints: const BoxConstraints(
                minHeight: 40,
                minWidth: 140,
              ),
              children: [
                Text('Active (${activeChits.length})'),
                Text('Completed (${completedChits.length})'),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ===== CHIT LIST =====
          Expanded(
            child: ListView.builder(
              itemCount: visibleChits.length,
              itemBuilder: (context, index) {
                final chit = visibleChits[index];

                final myEntries = chit.entries.fold<int>(
                  0,
                      (sum, e) => sum + e.shareCount,
                );

                final myProfit = chit.entries.fold<int>(
                  0,
                      (sum, e) => sum + e.profit(chit),
                );

                return GestureDetector(
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ChitDetailScreen(chit: chit),
                      ),
                    );
                    if (updated == true) setState(() {});
                  },
                  child: _mediumCard(
                    chit: chit,
                    myEntries: myEntries,
                    myProfit: myProfit,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= MEDIUM CARD =================

  Widget _mediumCard({
    required Chit chit,
    required int myEntries,
    required int myProfit,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE + PROFIT
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  chit.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '₹$myProfit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: myProfit > 0
                      ? Colors.greenAccent
                      : Colors.white60,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // META
          // AMOUNT
          Text(
            '₹${_formatAmount(chit.amount)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 4),

// MEMBERS + FREQUENCY
          Text(
            '${chit.totalMembers} members · '
                '${chit.frequency}-month(s)',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),

          const SizedBox(height: 6),

          // FOOTER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$myEntries entries',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
              Text(
                '${chit.remainingExecutions} remaining',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.orangeAccent,
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}
String _formatAmount(int amount) {
  final s = amount.toString();
  final buffer = StringBuffer();
  int count = 0;

  for (int i = s.length - 1; i >= 0; i--) {
    buffer.write(s[i]);
    count++;
    if (count == 3 && i != 0) {
      buffer.write(',');
      count = 0;
    }
  }
  return buffer.toString().split('').reversed.join();
}
