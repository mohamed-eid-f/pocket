import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_constants.dart';

enum SuffixType { clear, copy }

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.title,
    this.controller, // أضفنا هذه الخاصية
    this.maxLines = 1,
    this.maxLength,
    this.readOnly = false,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.icon,
    this.suffixType,
    this.initialValue,
    this.keyboard,
  });

  final String title;
  final TextEditingController? controller; // هنا
  final String? initialValue;
  final String? keyboard;
  final int maxLines;
  final bool readOnly;
  final int? maxLength;
  final Widget? icon;
  final SuffixType? suffixType;
  final void Function(String)? onChanged;
  final void Function(String?)? onSaved;
  final String? Function(String?)? validator;

  TextInputType keyboardType(String? keyboardString) {
    switch (keyboardString) {
      case "number":
        return TextInputType.number;
      case "email":
        return TextInputType.emailAddress;
      case "date":
        return TextInputType.datetime;
      default:
        return TextInputType.multiline;
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = AppColors.primary;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0.h),
      child: TextFormField(
        controller: controller, // الربط مع الـ Controller
        readOnly: readOnly,

        keyboardType: keyboardType(keyboard),
        initialValue: initialValue,
        maxLines: maxLines,
        maxLength: maxLength,
        onChanged: onChanged,
        onSaved: onSaved,
        validator: validator,
        style: TextStyle(
          color: Colors.black,
          fontSize: 14.sp,
          fontFamily: 'Cairo',
        ),
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: Colors.grey, width: 1.w),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: primaryBlue, width: 2.w),
          ),
          labelText: title,
          labelStyle: TextStyle(fontFamily: "Cairo", color: AppColors.primary),
          prefixIcon: icon,
          contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
          suffix: controller != null
              ? suffixType == SuffixType.clear
                    ? IconButton(
                        onPressed: () {
                          controller!.clear();
                        },
                        icon: Icon(Icons.close, size: 14.r),
                      )
                    : suffixType == SuffixType.copy
                    ? IconButton(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: controller!.text),
                          );
                        },
                        icon: Icon(Icons.copy, size: 14.r),
                      )
                    : SizedBox()
              : SizedBox(),
        ),
      ),
    );
  }
}
