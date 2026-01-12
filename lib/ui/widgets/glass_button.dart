import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class GlassButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final Color? color;
  final bool hasBorder;

  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.width,
    this.height,
    this.radius = AppTheme.radiusMedium,
    this.color,
    this.hasBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              width: width,
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              decoration: AppTheme.liquidGlassDecoration(
                radius: radius,
                color: color,
                border: hasBorder,
              ),
              child: Center(
                child: DefaultTextStyle(
                  style: AppTheme.labelBold(color: AppTheme.white),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final double size;
  final Color? color;
  final bool hasBorder;
  final double radius;

  const GlassIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.size = 24,
    this.color,
    this.hasBorder = true,
    this.radius = AppTheme.radiusMedium,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.liquidGlassDecoration(
                radius: radius,
                color: color,
                border: hasBorder,
              ),
              child: Icon(icon, size: size, color: AppTheme.white),
            ),
          ),
        ),
      ),
    );
  }
}
