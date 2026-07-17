import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';

class SignerSuccessModal extends ConsumerWidget {
  const SignerSuccessModal({super.key, required this.request});
  final DocumentRequest request;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.cancel_rounded,
                  color: Color(0xff250719),
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 56),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xff8fe7ca),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(4),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.successGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_rounded, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'eSign process completed successfully',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDarkValue,
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonDarkPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: Text(
                'Download PDF',
                style: AppTypography.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
