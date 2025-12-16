import '../models/chit.dart';
import '../models/chit_entry.dart';

extension EntryCalculator on ChitEntry {
  int profit(Chit chit) {
    return chit.singleChitProfit * shareCount;
  }
}
