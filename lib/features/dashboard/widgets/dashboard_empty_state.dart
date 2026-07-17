import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/typography.dart';
import 'add_case_button.dart';

class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.0,
            height: 80.0,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(40.0),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentLavender.withOpacity(0.2),
                  blurRadius: 10.0,
                  offset: const Offset(0.0, 4.0),
                ),
              ],
            ),
            child: const Icon(
              Icons.draw_outlined,
              size: 40.0,
              color: AppColors.accentLavender,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'You haven’t signed or sent any documents yet.',
            textAlign: TextAlign.center,
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'Start by uploading a petition or vakalat for eSign.',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textDarkGrey,
            ),
          ),
          const SizedBox(height: 32.0),
          const AddCaseButton(),
        ],
      ),
    );
  }
}
