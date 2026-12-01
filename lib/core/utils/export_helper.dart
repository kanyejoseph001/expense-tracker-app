import 'package:csv/csv.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import 'date_formatter.dart';

class ExportHelper {
  const ExportHelper._();

  static String transactionsToCsv(List<Transaction> transactions) {
    final rows = <List<dynamic>>[
      ['ID', 'Title', 'Type', 'Category', 'Amount', 'Date', 'Note', 'Recurring', 'Interval'],
      ...transactions.map(
        (t) => [
          t.id,
          t.title,
          t.isIncome ? 'income' : 'expense',
          t.category.label,
          t.amount.toStringAsFixed(2),
          DateFormatter.isoDate(t.date),
          t.note,
          t.isRecurring ? 'yes' : 'no',
          t.recurringInterval ?? '',
        ],
      ),
    ];

    return const ListToCsvConverter().convert(rows);
  }
}
