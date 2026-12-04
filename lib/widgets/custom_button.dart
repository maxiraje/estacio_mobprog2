import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:estacio_mobprog1/widgets/custom_text.dart';

class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    this.buttonType = 'filled',
    required this.buttonName,
    this.fontColor,
    this.backgroundColor,
    this.outlineColor = Colors.grey,
    required this.onPressed,
  });

  final String buttonType;
  final String buttonName;
  final Color? fontColor;
  final Color? backgroundColor;
  final Color outlineColor;
  final VoidCallback? onPressed;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  @override
  Widget build(BuildContext context) {
    final normalizedType = widget.buttonType.toLowerCase();

    if (normalizedType == 'outlined') {
      final resolvedFontColor = widget.fontColor ?? Colors.black87;
      return OutlinedButton(
        onPressed: widget.onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: resolvedFontColor,
          backgroundColor: widget.backgroundColor ?? Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: ScreenUtil().setHeight(8),
            horizontal: ScreenUtil().setWidth(24),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          side: BorderSide(color: widget.outlineColor),
        ),
        child: CustomText(
          text: widget.buttonName,
          fontSize: ScreenUtil().setSp(12),
          color: resolvedFontColor,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    final resolvedBgColor = widget.backgroundColor ?? const Color(0xFFEDE7F6);
    final resolvedFontColor = widget.fontColor ?? Colors.black87;

    return ElevatedButton(
      onPressed: widget.onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: resolvedBgColor,
        foregroundColor: resolvedFontColor,
        padding: EdgeInsets.symmetric(
          vertical: ScreenUtil().setHeight(8),
          horizontal: ScreenUtil().setWidth(24),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: CustomText(
        text: widget.buttonName,
        fontSize: ScreenUtil().setSp(12),
        color: resolvedFontColor,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}