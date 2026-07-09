import 'package:flutter/animation.dart';
import 'package:intl/intl.dart';

class HiveBoxes {
  // نمنع إنشاء كائن من الكلاس عبر الـ private constructor
  HiveBoxes._();

  // ثوابت أسماء الصناديق (Boxes) لقطع دابر الأخطاء الإملائية

  static const String walletBox = 'account_box';
  static const String savingBox = 'saving_box';
  static const String transactionBox = 'transaction_box';
  static const String categoryBox = 'category_box';
}

class AppColors {
  // نمنع إنشاء كائن من الكلاس عبر الـ private constructor
  AppColors._();

  static const Color gold = Color(0xFFD4AF37);
  static const Color blackBG = Color(0xFF1E293B);
  static const Color primary = Color(0xFF172A45);
  static const Color activeTabColor = Color(0xFF0D47A1);
  static const Color appBarBG = Color.fromARGB(255, 13, 161, 87);
  static const Color black70 = Color(0xFF333333);
  static const Color black24 = Color(0x3D000000);
  static const Color emerald = Color(0x3D50C878);
}

String createId({int plus = 0}) {
  DateTime now = DateTime.now().add(Duration(seconds: plus));
  String format = 'yyyyMMddHHmmss';
  String formattedDate = DateFormat(format).format(now);

  return formattedDate;
}

/// String format = 'yyyyMMddHHmmss';
/// String format = 'EEEE = Monday , hh:mm aa = 01:05 pm';
String formatDate(DateTime date, String format, {String? locale}) {
  String formattedDate = DateFormat(format, locale).format(date);

  return formattedDate;
}

void colorPrint(String color, String message) {
  switch (color.toLowerCase()) {
    case "red":
      print('\u001b[31m$message\u001b[0m');
      break;
    case "green":
      print('\u001b[32m$message\u001b[0m');
      break;
    case "yellow":
      print('\u001b[33m$message\u001b[0m');
      break;
    case "magenta":
      print('\u001b[35m$message\u001b[0m');
      break;
    case "cyan":
      print('\u001b[36m$message\u001b[0m');
      break;
    default:
      print('\u001b[34m$message\u001b[0m');

      break;
  }
}
