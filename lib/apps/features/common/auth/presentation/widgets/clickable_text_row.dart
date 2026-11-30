import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:flutter/material.dart';

class ClickableTextRow extends StatelessWidget {
  const ClickableTextRow({
    super.key,
    required this.text1,
    required this.text2,
    required this.onTap,
  });

  final String text1;
  final String text2;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text1, style: context.regular14primaryLight),
        GestureDetector(
          onTap: onTap,
          child: Text(text2, style: context.regular14primaryLight),
        ),
      ],
    );
  }
}
