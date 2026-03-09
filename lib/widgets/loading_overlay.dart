import 'package:flutter/material.dart';

import '../app/colors.dart';

/// A full-screen semi-transparent loading overlay.
///
/// Usage: Wrap a [Stack] child with this widget and toggle [isLoading].
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    required this.isLoading,
    required this.child,
    super.key,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: AppColors.scaffold.withValues(alpha: 0.7),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
            ),
          ),
      ],
    );
  }
}
