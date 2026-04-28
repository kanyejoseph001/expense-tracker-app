import 'package:hive/hive.dart';
import 'category.dart';

part 'transaction.g.dart';

enum TransactionType { income, expense }

@HiveType(typeId: 0)
class Transaction extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late int categoryIndex;

  @HiveField(4)
  late int typeIndex;

  @HiveField(5)
  late DateTime date;

  @HiveField(6)
  late String note;

  @HiveField(7)
  late bool isRecurring;

  @HiveField(8)
  String? recurringInterval;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryIndex,
    required this.typeIndex,
    required this.date,
    this.note = '',
    this.isRecurring = false,
    this.recurringInterval,
  });

  // ✅ These getters fix the .category.icon / .color / .label errors
  TransactionCategory get category =>
      TransactionCategory.values[categoryIndex];

  TransactionType get type => TransactionType.values[typeIndex];

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;

  double get signedAmount => isExpense ? -amount : amount;
}