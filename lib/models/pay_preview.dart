import 'package:flutter/material.dart';
import 'chit.dart';

class PayPreview {
  final Chit chit;
  final DateTime month;
  final int amount;

  PayPreview({
    required this.chit,
    required this.month,
    required this.amount,
  });
}
