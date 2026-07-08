import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension StringExtensions on DateTime {
  String formatDate(String format, {String? locale}) {
    return DateFormat(format, locale).format(this);
  }
}

extension BoolExtension on String {
  bool isNullOrEmpty() {
    return isEmpty;
  }
}

Future<DateTime?> selectDate(BuildContext context, {DateTime? date}) async {
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: date ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    // Optional: Force the user to type the date instead of using the grid
    initialEntryMode: DatePickerEntryMode.calendar,
  );
  if (picked != null) {
    return picked;
    // Format options:
    // String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
    // // Result: "2026-05-15"

    // String readableDate = DateFormat('MMMM d, yyyy').format(picked);
    // // return formattedDate;
    // return readableDate;
  }
  return null;
}

int differenceBetweenDates(DateTime startDate, DateTime endDate) {
  // 2. حساب الفرق (EndDate - StartDate)
  Duration difference = endDate.difference(startDate);

  // 3. الحصول على الفرق بالأيام
  int daysBetween = difference.inDays;
  return daysBetween;
}

void showSnackbar(BuildContext context, String msg, Color color) {
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
        textAlign: TextAlign.center,
      ),
      backgroundColor: color,

      behavior: SnackBarBehavior.floating, // Makes it float like a toast
      duration: const Duration(seconds: 3), // Auto-dismisses
      width: 280.0, // Limits width to resemble a traditional toast shape
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
    ),
  );
}
