import 'package:flutter/material.dart';

enum TransactionCategory {
  food,
  transport,
  dining,
  shopping,
  salary,
  investment,
  technology,
  entertainment,
  health,
  other,
}

extension CategoryExtension on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food: return 'Food';
      case TransactionCategory.transport: return 'Transport';
      case TransactionCategory.dining: return 'Dining';
      case TransactionCategory.shopping: return 'Shopping';
      case TransactionCategory.salary: return 'Salary';
      case TransactionCategory.investment: return 'Investment';
      case TransactionCategory.technology: return 'Technology';
      case TransactionCategory.entertainment: return 'Entertainment';
      case TransactionCategory.health: return 'Health';
      case TransactionCategory.other: return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionCategory.food: return Icons.restaurant;
      case TransactionCategory.transport: return Icons.directions_car;
      case TransactionCategory.dining: return Icons.local_dining;
      case TransactionCategory.shopping: return Icons.shopping_bag;
      case TransactionCategory.salary: return Icons.account_balance_wallet;
      case TransactionCategory.investment: return Icons.trending_up;
      case TransactionCategory.technology: return Icons.devices;
      case TransactionCategory.entertainment: return Icons.movie;
      case TransactionCategory.health: return Icons.health_and_safety;
      case TransactionCategory.other: return Icons.more_horiz;
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food: return const Color(0xFFFF6B6B);
      case TransactionCategory.transport: return const Color(0xFF4ECDC4);
      case TransactionCategory.dining: return const Color(0xFFFFBE0B);
      case TransactionCategory.shopping: return const Color(0xFFFF006E);
      case TransactionCategory.salary: return const Color(0xFF00C853);
      case TransactionCategory.investment: return const Color(0xFF3D5AF1);
      case TransactionCategory.technology: return const Color(0xFF7B2FBE);
      case TransactionCategory.entertainment: return const Color(0xFFFF9500);
      case TransactionCategory.health: return const Color(0xFF00B4D8);
      case TransactionCategory.other: return const Color(0xFF8A8A9A);
    }
  }
}