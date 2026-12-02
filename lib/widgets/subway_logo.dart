import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Simple text logo: "SUB" in white and "WAY" in yellow on a green badge.
class SubwayLogo extends StatelessWidget {
  final double fontSize;

  const SubwayLogo({super.key, this.fontSize = 40});

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: 1.5,
    );

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: fontSize * 0.6, vertical: fontSize * 0.25),
      decoration: BoxDecoration(
        color: AppTheme.subwayGreen,
        borderRadius: BorderRadius.circular(fontSize * 0.4),
        border: Border.all(color: AppTheme.subwayYellow, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('SUB', style: textStyle.copyWith(color: Colors.white)),
          Text('WAY', style: textStyle.copyWith(color: AppTheme.subwayYellow)),
        ],
      ),
    );
  }
}
