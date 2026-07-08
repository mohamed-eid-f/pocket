import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_constants.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.title,
    this.onPressed,
    this.icon,
    this.fill = true,
    this.primaryColor = AppColors.primary,
    this.secondaryColor = Colors.white,
    this.cornerRadius = 12,
    this.height = 50,
    this.isLoading = false,
  });

  final String title;
  final bool fill;
  final bool isLoading;
  final double cornerRadius;
  final double height;
  final void Function()? onPressed;
  final Widget? icon;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    final Color contentColor = fill ? secondaryColor : primaryColor;

    return InkWell(
      onTap: onPressed,
      child: Container(
        height: height.h,
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
        padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cornerRadius.r),
          color: onPressed == null
              ? Colors.grey
              : fill
              ? primaryColor
              : secondaryColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4.r,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            style: BorderStyle.solid,
            width: 1.5.w,
            color: primaryColor,
          ),
        ),
        child: isLoading
            ? Center(
                child: SizedBox(
                  height: 24.h,
                  width: 24.h,
                  child: CircularProgressIndicator(
                    color: contentColor,
                    strokeWidth: 2.5,
                  ),
                ),
              )
            : AutoMarqueeText(
                text: title,
                icon: icon,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: contentColor,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
                // blankSpace: 20.0,
                // velocity: 30.0,
              ),
      ),
    );
  }
}

class AutoMarqueeText extends StatefulWidget {
  final String text;
  final Widget? icon;
  final TextStyle style;

  const AutoMarqueeText({
    super.key,
    required this.text,
    this.icon,
    this.style = const TextStyle(),
  });

  @override
  State<AutoMarqueeText> createState() => _AutoMarqueeTextState();
}

class _AutoMarqueeTextState extends State<AutoMarqueeText> {
  bool _hasOverflow = false;
  double _allocatedWidth = 0.0;
  final GlobalKey _containerKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  bool _movingForward = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AutoMarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.icon != widget.icon) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
    }
  }

  void _checkOverflow() {
    if (!mounted) return;

    final renderBox =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    double availableWidth = renderBox.size.width;
    if (availableWidth <= 0) {
      availableWidth = MediaQuery.sizeOf(context).width - 64.w;
    }

    final double iconWidth = widget.icon != null ? 28.w : 0.0;
    final double maxTextWidth = availableWidth - iconWidth;

    final textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();

    setState(() {
      _hasOverflow = textPainter.width > maxTextWidth;
      _allocatedWidth = maxTextWidth;
    });

    // بدء الحركة العكسية التلقائية إذا وجد overflow
    if (_hasOverflow) {
      // إعطاء مهلة قصيرة ثانية واحدة قبل بدء أول حركة لراحة العين
      Future.delayed(const Duration(seconds: 1), _startPingPongAnimation);
    }
  }

  void _startPingPongAnimation() async {
    if (!mounted || !_scrollController.hasClients) return;

    final maxExtent = _scrollController.position.maxScrollExtent;

    // إذا وصلنا لنهاية المسار أو البداية، نقوم بعكس الاتجاه وسرعة الحركة
    if (maxExtent > 0) {
      double target = _movingForward ? maxExtent : 0.0;

      // حساب وقت الحركة بناءً على طول النص (حوالي 30 بكسل في الثانية لحركة مريحة)
      int durationMs = ((maxExtent - _scrollController.offset).abs() * 30)
          .toInt();
      durationMs = durationMs < 1000 ? 1000 : durationMs;

      await _scrollController.animateTo(
        target,
        duration: Duration(milliseconds: durationMs),
        curve: Curves.linear,
      );

      // الانتظار ثانية واحدة عند الوصول للنهاية قبل العودة بالاتجاه المعاكس
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        _movingForward = !_movingForward;
        _startPingPongAnimation(); // تكرار الحلقة بشكل مستمر وعكسي
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      key: _containerKey,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[widget.icon!, SizedBox(width: 8.w)],
        if (_hasOverflow && _allocatedWidth > 0)
          SizedBox(
            width: _allocatedWidth,
            height: 30.h,
            child: IgnorePointer(
              // منع المستخدم من سحب النص يدوياً للحفاظ على حركة الـ Animation
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Text(widget.text, style: widget.style, maxLines: 1),
              ),
            ),
          )
        else
          Flexible(
            child: Text(
              widget.text,
              style: widget.style,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
