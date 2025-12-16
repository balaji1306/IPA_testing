import '../models/chit.dart';

class ChitStore {
  ChitStore._();
  static final instance = ChitStore._();

  final List<Chit> chits = [];
}
