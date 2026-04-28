import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 1)
class Budget extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late int categoryIndex;

  @HiveField(2)
  late double limitAmount;

  @HiveField(3)
  late DateTime startDate;

  @HiveField(4)
  late DateTime endDate;

  @HiveField(5)
  late String period; // 'weekly', 'monthly'

  Budget({
    required this.id,
    required this.categoryIndex,
    required this.limitAmount,
    required this.startDate,
    required this.endDate,
    required this.period,
  });
}