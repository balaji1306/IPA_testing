import 'execution_log.dart';
import 'chit_entry.dart';

class Chit {
  final String name;
  final int amount;
  final int totalMembers;
  final int frequency;
  final int startMonth;
  final int startYear;

  final List<ExecutionLog> executionLogs = [];
  final List<ChitEntry> entries = [];
  bool isPaymentMonth(int year, int month) {
    final current = year * 12 + (month - 1);
    final start = startYear * 12 + (startMonth - 1);
    final diff = current - start;

    return diff >= 0 && diff % frequency == 0;
  }

  bool isPaymentDueThisMonth() {
    final now = DateTime.now();
    return isPaymentMonth(now.year, now.month);
  }
  bool isPayMonth(int year, int month) {
    final currentIndex = year * 12 + (month - 1);
    final diff = currentIndex - startIndex;

    if (diff < 0) return false;
    return diff % frequency == 0;
  }

  Chit({
    required this.name,
    required this.amount,
    required this.totalMembers,
    required this.frequency,
    required this.startMonth,
    required this.startYear,
  });

  // ---- helpers ----
  int _monthIndex(int y, int m) => y * 12 + (m - 1);
  int get startIndex => _monthIndex(startYear, startMonth);

  int cycleIndex(int y, int m) =>
      (_monthIndex(y, m) - startIndex) ~/ frequency;

  // ---- execution ----
  int get totalExecutions =>
      executionLogs.fold(0, (s, e) => s + e.executedCount);

  int get remainingExecutions =>
      totalMembers - totalExecutions;

  int get cyclesUsed =>
      executionLogs
          .map((e) => cycleIndex(e.year, e.month))
          .toSet()
          .length;

  int get currentCycleIndex => cyclesUsed;

  DateTime cycleToDate(int cycle) {
    return DateTime(startYear, startMonth + cycle * frequency);
  }

  // ---- PROFIT (LOCKED LOGIC) ----
  int get installmentAmount =>
      (amount / totalMembers).round();

  int get skippedInstallments =>
      totalExecutions - cyclesUsed;

  int get singleChitProfit =>
      skippedInstallments * installmentAmount;

  int get monthsPaid =>
      cyclesUsed;

// Total money paid so far
  int get totalPaid =>
      monthsPaid * installmentAmount;


  // ---- estimation ----
  DateTime? get estimatedEndDate {
    if (cyclesUsed == 0) return null;

    final avg = totalExecutions / cyclesUsed;
    if (avg <= 0) return null;

    final remainingCycles =
    (remainingExecutions / avg).ceil();

    return cycleToDate(currentCycleIndex + remainingCycles);


  }
}
