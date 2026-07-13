import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_constants.dart';
import 'auto_marquee_text.dart';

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
