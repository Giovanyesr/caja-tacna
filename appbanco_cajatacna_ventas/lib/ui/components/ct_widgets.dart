import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CtCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? margin;
  final Color? color;
  final bool withGoldBorder;
  final VoidCallback? onTap;

  const CtCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.withGoldBorder = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: margin ?? 8),
      child: Material(
        color: color ?? AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: withGoldBorder ? AppColors.primaryRed.withAlpha(60) : AppColors.borderLight,
                width: withGoldBorder ? 1 : 0.5,
              ),
            ),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class CtSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Color? color;

  const CtSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 3, height: 18, decoration: BoxDecoration(
            color: color ?? AppColors.primaryRed,
            borderRadius: BorderRadius.circular(2),
          )),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600,
            color: color ?? AppColors.primaryRed,
          )),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

class CtStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final double fontSize;

  const CtStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withAlpha(80), width: 0.5),
      ),
      child: Text(label, style: TextStyle(
        fontSize: fontSize, color: color, fontWeight: FontWeight.w500,
      )),
    );
  }
}

class CtStatIndicator extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData? icon;

  const CtStatIndicator({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) Icon(icon, color: color, size: 18),
        if (icon != null) const SizedBox(height: 2),
        Text(value, style: TextStyle(
          fontWeight: FontWeight.bold, color: color, fontSize: 16,
        )),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
      ],
    );
  }
}

class CtGoldButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const CtGoldButton({
    super.key,
    required this.label,
    this.icon = Icons.arrow_forward,
    this.isLoading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: isLoading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Icon(icon, size: 20),
        label: Text(isLoading ? 'Procesando...' : label),
        onPressed: isLoading ? null : onPressed,
      ),
    );
  }
}

class CtEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const CtEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textLight.withAlpha(80)),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(color: AppColors.textLight)),
          ],
        ),
      ),
    );
  }
}

class CtInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const CtInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w500,
              color: valueColor ?? AppColors.textDark,
            )),
          ),
        ],
      ),
    );
  }
}
