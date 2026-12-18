import 'package:intl/intl.dart';

String formatRupiah(int value) =>
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
        .format(value);

String formatDate(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

String formatMonth(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);
