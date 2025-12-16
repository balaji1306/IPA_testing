import 'chit.dart';

class ChitEntry {
  final String name;
  final int shareCount;
  final int receivedAmount;

  ChitEntry({
    required this.name,
    required this.shareCount,
    required this.receivedAmount,
  });

  /// 💸 Monthly payment for this entry
  /// This is NOT execution-based
  /// This depends only on whether this month is a pay month
  int monthlyPay(Chit chit, bool isPayMonth) {
    if (!isPayMonth) return 0;

    return chit.installmentAmount * shareCount;
  }

  int profit(Chit chit) {
    return chit.singleChitProfit * shareCount;

  }
}

