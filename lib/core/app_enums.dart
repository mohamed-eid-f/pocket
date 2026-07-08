import 'package:flutter/material.dart';

enum EventType {
  session, // جلسة محكمة
  procedure, // إجراء (إيداع مذكرات، سداد رسوم...)
  instruction, // تعليمات وتوجيهات موجهة للموكل
}

enum ProjectStatus { inProgress, pending, postponed, completed, cancelled }

enum TypeStatus {
  session,
  administrative,
  prepare,
  contracts,
  meeting,
  enterprise,
  instruction,
}

enum ProjectType { cases, other }

enum SuffixType { clear, copy }

enum AdministrativeServiceType {
  companyFormation, // تأسيس شركات
  civilStatus, // أحوال مدنية (تعديل بيانات)
  governmentAgency, // إجراءات في الوزارات والجهات المختلفة
}

enum LegalWorkStatus {
  /// جاري العمل (تحت الإجراء والبحث)
  inProgress,

  /// معلق (في انتظار مستندات من الموكل أو قرار جهة حكومية)
  pending,

  /// مؤجل (جلسة مؤجلة أو موقوفة جزئياً)
  postponed,

  /// مكتمل (تم صدور الحكم أو إنهاء التأسيس والخدمة بنجاح)
  completed,

  /// ملغي (تم سحب القضية أو إلغاء المعاملة بطلب من العميل)
  cancelled,
}

/// ملحق (Extension) لتسهيل جلب النصوص العربية والألوان بذكاء داخل الشاشات
extension LegalWorkStatusExtension on ProjectStatus {
  // جلب الاسم العربي للحالة فوراً لعرضه داخل الـ Chip أو الـ Text
  String get arabicName {
    switch (this) {
      case ProjectStatus.inProgress:
        return 'متداولة';
      case ProjectStatus.pending:
        return 'معلق';
      case ProjectStatus.postponed:
        return 'مؤجل';
      case ProjectStatus.completed:
        return 'مكتمل';
      case ProjectStatus.cancelled:
        return 'ملغي';
    }
  }

  // جلب لون مخصص لكل حالة ليعطي واجهة التطبيق شكلاً احترافياً وسهل القراءة
}

extension EventStatusExtension on TypeStatus {
  // جلب الاسم العربي للحالة فوراً لعرضه داخل الـ Chip أو الـ Text
  String get arabicName {
    switch (this) {
      case TypeStatus.prepare:
        return "تحضير";
      case TypeStatus.administrative:
        return "إداري";
      case TypeStatus.instruction:
        return "تعليمات";
      case TypeStatus.contracts:
        return "عقود";
      case TypeStatus.meeting:
        return "مقابلة";
      case TypeStatus.enterprise:
        return "شركات";
      case TypeStatus.session:
        return "جلسات";
    }
  }

  /// '1'  -> أزرق فاتح (Lavender)
  /// '2'  -> أخضر فاتح (Sage)      -> [مقترح: أعمال إدارية وتجهيز أوراق]
  /// '3'  -> بنفسجي (Grape)        -> [مقترح: استشارات قانونية]
  /// '4'  -> وردي (Flamingo)
  /// '5'  -> أصفر (Banana)         -> [مقترح: مراجعة وصياغة عقود]
  /// '6'  -> برتقالي (Tangerine)   -> [إداري]
  /// '7'  -> أزرق داكن (Peacock)   -> [مقترح: مقابلات الموكلين]
  /// '8'  -> رمادي (Graphite)      -> [مقترح: مواعيد مؤجلة أو منتهية]
  /// '9'  -> أزرق ملكي (Blueberry) -> [اللون الافتراضي لجوجل]
  /// '10' -> أخضر داكن (Basil)     -> [مقترح: تأسيس الشركات والاستثمار]
  /// '11' -> أحمر (Tomato)         -> [💥 هام جداً: جلسات المحاكم والنطق بالأحكام]

  Color get eventChipColor {
    switch (this) {
      case TypeStatus.administrative:
        return Color.fromARGB(255, 104, 233, 186);

      case TypeStatus.prepare:
        return Color.fromARGB(255, 250, 163, 86);

      case TypeStatus.instruction:
        return Color.fromARGB(255, 181, 89, 251);

      case TypeStatus.contracts:
        return Color.fromARGB(255, 248, 210, 72);

      case TypeStatus.meeting:
        return Color.fromARGB(255, 57, 215, 221);

      case TypeStatus.enterprise:
        return Color.fromARGB(255, 57, 186, 48);

      case TypeStatus.session:
        return Color(0xFFDC2127);
    }
  }

  // جلب لون مخصص لكل حالة ليعطي واجهة التطبيق شكلاً احترافياً وسهل القراءة
}

Color getcolor(String status) {
  switch (status) {
    case 'معلق':
      return const Color(0xFFD4AF37); // ذهبي / برتقالي (تنبيه بانتظار شيء)
    case 'مؤجل':
      return Colors.purple.shade700; // بنفسجي (مؤجل أو موقوف مؤقتاً)
    case 'مكتمل':
      return Colors.green.shade700; // أخضر (تم التشطيب والإنجاز بنجاح)
    case 'ملغي':
      return Colors.red.shade700; // أحمر (ملغي أو مغلق)
    default:
      return const Color(0xFF0D47A1); // أزرق ملكي (يدل على الحركة والنشاط)
  }
}
