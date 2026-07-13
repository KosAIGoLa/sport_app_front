import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../theme/app_theme.dart';

class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.child,
    this.height,
  });

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
      ),
      child: Stack(
        children: [
          // Soft mesh orbs
          Positioned(
            top: -50,
            right: -40,
            child: _Orb(
              size: 200,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Positioned(
            top: 30,
            right: 50,
            child: _Orb(
              size: 110,
              color: AppColors.accentGreen.withValues(alpha: 0.22),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: _Orb(
              size: 140,
              color: AppColors.primaryDeep.withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 80,
            child: _Orb(
              size: 50,
              color: AppColors.softPink.withValues(alpha: 0.2),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: top),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class SearchBarField extends StatelessWidget {
  const SearchBarField({
    super.key,
    this.hint = AppStrings.searchHint,
    this.onTap,
    this.onChanged,
    this.light = false,
  });

  final String hint;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: light
            ? AppColors.borderLight
            : Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: light
            ? Border.all(color: AppColors.border)
            : Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: light
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: TextField(
        onTap: onTap,
        onChanged: onChanged,
        style: TextStyle(
          color: light ? AppColors.textPrimary : Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: light ? AppColors.primaryPurple : Colors.white,
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: light ? AppColors.tabInactive : Colors.white70,
            size: 22,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 42),
          hintText: hint,
          hintStyle: TextStyle(
            color: light
                ? AppColors.tabInactive
                : Colors.white.withValues(alpha: 0.72),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
