enum RecurringInterval {
  daily,
  weekly,
  monthly,
}

extension RecurringIntervalExtension on RecurringInterval {
  String get key => name;

  String get label {
    switch (this) {
      case RecurringInterval.daily:
        return 'Daily';
      case RecurringInterval.weekly:
        return 'Weekly';
      case RecurringInterval.monthly:
        return 'Monthly';
    }
  }

  static RecurringInterval fromKey(String? value) {
    return RecurringInterval.values.firstWhere(
      (interval) => interval.key == value,
      orElse: () => RecurringInterval.monthly,
    );
  }
}
