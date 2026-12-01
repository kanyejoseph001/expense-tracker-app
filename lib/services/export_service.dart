import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/export_helper.dart';
import '../models/transaction.dart';

class ExportService {
  const ExportService();

  /// Exports [transactions] as CSV and opens the platform share sheet.
  /// Returns the generated CSV string.
  Future<String> exportTransactionsCsv(List<Transaction> transactions) async {
    final csvContent = ExportHelper.transactionsToCsv(transactions);
    final fileName =
        'sovereign_ledger_${DateFormatter.isoDate(DateTime.now())}.csv';

    if (kIsWeb) {
      await Share.share(csvContent, subject: fileName);
      return csvContent;
    }

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(csvContent);
    await Share.shareXFiles([XFile(file.path)], subject: fileName);
    return csvContent;
  }
}
