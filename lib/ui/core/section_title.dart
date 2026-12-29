import 'package:flutter/material.dart';
import 'package:mmusic/common/color_extension.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 15),
      child: Text(
        title,
        style: TextStyle(
          color: TColor.primaryText,
          fontSize: 25,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
