import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/typography.dart';

class PurpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String backText;
  final String? centerTitle;
  final Widget? rightAction;
  final VoidCallback? onBackPressed;

  const PurpleAppBar({
    Key? key,
    this.backText = 'Back',
    this.centerTitle,
    this.rightAction,
    this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1F0D19), Color(0xFF3A162B)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onBackPressed ?? () => Navigator.pop(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back, size: 20.0, color: Colors.white),
                const SizedBox(width: 8.0),
                Text(
                  backText,
                  style: AppTypography.inter(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (centerTitle != null)
            Text(
              centerTitle!,
              style: AppTypography.urbanist(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          if (rightAction != null)
            rightAction!
          else
            const SizedBox(width: 48.0),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56.0);
}
