import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transaction_model.dart';
import 'finance_logic.dart';

class ExportService {
  /// Menulis CSV ke folder sementara lalu membuka menu bagikan/simpan.
  Future<void> exportCsv(List<TransactionModel> list) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/transaksi_$stamp.csv');
    await file.writeAsString(FinanceLogic.toCsv(list));
    await Share.shareXFiles([XFile(file.path)], text: 'Data transaksi');
  }
}
