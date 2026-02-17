import 'package:flutter/material.dart';
import 'package:veneers_app/core/theme.dart';

class AppGradientButton extends StatelessWidget {
  const AppGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient,
    this.padding = const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
    this.expand = true,
    this.isLoading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final LinearGradient? gradient;
  final EdgeInsetsGeometry padding;
  final bool expand;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final baseGradient = gradient ?? AppGradients.primaryButton;
    final enabled = onPressed != null && !isLoading;
    final effectiveGradient = enabled
        ? baseGradient
        : LinearGradient(
            colors: baseGradient.colors
                .map((color) => Color.lerp(color, Colors.white, 0.45)!)
                .toList(),
            begin: baseGradient.begin,
            end: baseGradient.end,
          );
    final radius = BorderRadius.circular(24);

    final buttonChild = isLoading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          );

    final elevatedButton = ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        padding: padding,
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: buttonChild,
    );

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.85),
            offset: const Offset(-6, -6),
            blurRadius: 18,
          ),
          BoxShadow(
            color: const Color(0x441C1B33),
            offset: const Offset(8, 18),
            blurRadius: 26,
          ),
        ],
      ),
      child: elevatedButton,
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: decorated);
    }
    return decorated;
  }
}
