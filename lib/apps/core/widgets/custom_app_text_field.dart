import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:flutter/material.dart';

enum AppTextFieldType {
  text,
  email,
  password,
  phone,
  number,
  search,
  multiline,
}

class CustomAppTextField extends StatefulWidget {
  const CustomAppTextField({
    super.key,
    required this.hintText,
    this.type = AppTextFieldType.text,
    this.controller,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.label,
    this.border,
    this.textAlign,
    this.textFieldKey,
  });

  final String hintText;
  final AppTextFieldType type;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? label;
  final InputBorder? border;
  final TextAlign? textAlign;
  final Key? textFieldKey;

  @override
  State<CustomAppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<CustomAppTextField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final isPassword = widget.type == AppTextFieldType.password;
    final isMultiline = widget.type == AppTextFieldType.multiline;
    final isSearch = widget.type == AppTextFieldType.search;
    final isEmail = widget.type == AppTextFieldType.email;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final passwordVisibilityButton = IconButton(
      onPressed: () {
        setState(() {
          _obscurePassword = !_obscurePassword;
        });
      },
      icon: Icon(
        _obscurePassword ? Icons.visibility_off : Icons.visibility,
        color: AppColors.textSub,
      ),
    );

    return TextFormField(
      key: widget.textFieldKey,

      controller: widget.controller,
      validator: widget.validator,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: _getKeyboardType(),
      textDirection: isEmail ? TextDirection.ltr : Directionality.of(context),
      textAlign:
          widget.textAlign ??
          (isEmail && isRtl
              ? TextAlign.right
              : isEmail
              ? TextAlign.left
              : TextAlign.start),
      textInputAction:
          widget.textInputAction ??
          (isMultiline
              ? TextInputAction.newline
              : isSearch
              ? TextInputAction.search
              : TextInputAction.next),
      maxLines: isMultiline ? 4 : 1,
      minLines: isMultiline ? 3 : 1,
      style: context.regular16textSub,
      decoration: InputDecoration(
        label: widget.label,
        hintText: widget.hintText,
        hintStyle: context.light16textSub,
        prefixIcon: widget.prefixIcon,

        filled: true,
        fillColor: AppColors.white,

        contentPadding: EdgeInsets.symmetric(
          horizontal: context.w(15),
          vertical: context.h(16),
        ),

        border:
            widget.border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                context.r(isSearch ? 30 : 12),
              ),
              borderSide: BorderSide.none,
            ),

        enabledBorder:
            widget.border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                context.r(isSearch ? 30 : 12),
              ),
              borderSide: BorderSide.none,
            ),

        focusedBorder:
            widget.border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                context.r(isSearch ? 30 : 12),
              ),
              borderSide: BorderSide.none,
            ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.r(12)),
          borderSide: const BorderSide(color: AppColors.danger),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.r(12)),
          borderSide: const BorderSide(color: AppColors.danger),
        ),

        errorStyle: const TextStyle(height: 1.2),

        suffixIcon: isPassword ? passwordVisibilityButton : widget.suffixIcon,
      ),
    );
  }

  TextInputType _getKeyboardType() {
    switch (widget.type) {
      case AppTextFieldType.email:
        return TextInputType.emailAddress;

      case AppTextFieldType.phone:
        return TextInputType.phone;

      case AppTextFieldType.number:
        return const TextInputType.numberWithOptions(decimal: true);

      case AppTextFieldType.multiline:
        return TextInputType.multiline;

      case AppTextFieldType.password:
        return TextInputType.visiblePassword;

      case AppTextFieldType.search:
      case AppTextFieldType.text:
        return TextInputType.text;
    }
  }
}
