import 'package:flutter/material.dart';

class PocketMoneyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 1. الخلفية الدائرية المتدرجة باللون النيلي
    final bgGradient = LinearGradient(
      colors: [Colors.indigo.shade800, Colors.indigo.withValues(alpha: 0.5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    paint.shader = bgGradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );
    paint.shader = null;

    // 2. جسم المحفظة الأبيض
    paint.color = Colors.white.withValues(alpha: 0.9);
    final walletRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.25,
        size.height * 0.38,
        size.width * 0.5,
        size.height * 0.34,
      ),
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(walletRect, paint);

    // 3. غطاء المحفظة والقفل
    paint.color = Colors.indigo.shade100;
    final flapRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.55,
        size.height * 0.44,
        size.width * 0.22,
        size.height * 0.12,
      ),
      Radius.circular(size.width * 0.02),
    );
    canvas.drawRRect(flapRect, paint);

    paint.color = Colors.indigo.shade800;
    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.5),
      size.width * 0.015,
      paint,
    );

    // 4. سهم النمو الصاعد باللون الأخضر الزمردي (Teal)
    paint.color = Colors.teal.shade400;
    paint.strokeWidth = size.width * 0.045;
    paint.style = PaintingStyle.stroke;
    paint.strokeCap = StrokeCap.round;
    paint.strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(size.width * 0.32, size.height * 0.48);
    path.lineTo(size.width * 0.44, size.height * 0.36);
    path.lineTo(size.width * 0.54, size.height * 0.42);
    path.lineTo(size.width * 0.72, size.height * 0.24);
    canvas.drawPath(path, paint);

    // رأس السهم
    paint.style = PaintingStyle.fill;
    final arrowHead = Path();
    arrowHead.moveTo(size.width * 0.72, size.height * 0.24);
    arrowHead.lineTo(size.width * 0.62, size.height * 0.24);
    arrowHead.lineTo(size.width * 0.72, size.height * 0.34);
    arrowHead.close();
    canvas.drawPath(arrowHead, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 💡 الودجت الجاهزة للاستخدام المباشر في أي مكان وتتحكم في حجمها عبر الـ size
class PocketMoneyAppLogo extends StatelessWidget {
  final double size;
  const PocketMoneyAppLogo({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: PocketMoneyLogoPainter(),
    );
  }
}
