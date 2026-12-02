import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Displays the crisp MetalCalc application logo mark with rounded corners.
class AppLogoMark extends StatelessWidget {
  const AppLogoMark({
    this.size = 36,
    this.borderRadius = 9,
    super.key,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        AppConstants.appLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: Theme.of(context).colorScheme.primary,
          alignment: Alignment.center,
          child: Icon(
            Icons.calculate,
            color: Theme.of(context).colorScheme.onPrimary,
            size: size * 0.56,
          ),
        ),
      ),
    );
  }
}
