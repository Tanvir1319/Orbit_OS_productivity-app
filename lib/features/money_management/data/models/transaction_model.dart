import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: HiveBoxes.transactionTypeId)
class TransactionModel extends HiveObject {
  TransactionModel({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
    this.colorValue = 0xFF0F8B8D,
    this.currencySymbol = '৳',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double amount;

  /// 'Income', 'Expense', 'Loan Taken', 'Loan Given'
  @HiveField(3)
  final String type;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final DateTime date;

  @HiveField(6)
  final String? note;

  @HiveField(7)
  final int colorValue;

  @HiveField(8)
  final String currencySymbol;

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'amount': amount,
        'type': type,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
        'colorValue': colorValue,
        'currencySymbol': currencySymbol,
      };

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String,
        description: json['description'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String? ?? 'Expense',
        category: json['category'] as String? ?? 'Others',
        date: DateTime.parse(json['date'] as String),
        note: json['note'] as String?,
        colorValue: json['colorValue'] as int? ?? 0xFF0F8B8D,
        currencySymbol: json['currencySymbol'] as String? ?? '৳',
      );
}
