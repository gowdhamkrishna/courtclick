import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/typography.dart';

class DashboardHeader extends StatelessWidget {
  final VoidCallback onMenuPressed;

  const DashboardHeader({
    Key? key,
    required this.onMenuPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.arrow_back_ios,
                size: 16.0,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 4.0),
              Text(
                'Back',
                style: AppTypography.inter(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          Text(
            'eSign',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.search,
                  size: 22.0,
                  color: AppColors.primaryDark,
                ),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 16.0),
              IconButton(
                icon: const Icon(
                  Icons.menu,
                  size: 22.0,
                  color: AppColors.primaryDark,
                ),
                onPressed: onMenuPressed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
