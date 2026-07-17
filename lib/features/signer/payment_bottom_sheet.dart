import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'aadhaar_verification_modal.dart';

class PaymentBottomSheet extends ConsumerStatefulWidget {
  final DocumentRequest request;

  const PaymentBottomSheet({super.key, required this.request});

  @override
  ConsumerState<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends ConsumerState<PaymentBottomSheet> {
  String _step = 'choose';

  Future<void> _startPayment() async {
    setState(() => _step = 'processing');
    ref.read(appStateProvider.notifier).updatePaymentStatus('processing');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _step = 'success');
    ref.read(appStateProvider.notifier).updatePaymentStatus('success');
  }

  void _continueToSigning() {
    Navigator.pop(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AadhaarVerificationModal(request: widget.request),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 2,
                color: const Color(0xffb5a0bc),
              ),
            ),
            const SizedBox(height: 16),
            if (_step == 'choose')
              _required()
            else if (_step == 'processing')
              _processing()
            else
              _success(),
          ],
        ),
      ),
    );
  }

  Widget _required() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(
        'Payment Required!',
        Icons.info_rounded,
        const Color(0xffd6870b),
        dismissible: true,
      ),
      const SizedBox(height: 18),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 19),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xffdc7658), Color(0xffb34279)],
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.diamond_rounded,
                  color: Color(0xff9eddf5),
                  size: 17,
                ),
                const SizedBox(width: 9),
                Text(
                  'eSign Petition',
                  style: AppTypography.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _benefit(
              'Request certified true copy of 01 Judgement\n    and 03 Interim orders',
            ),
            _benefit('Get updates when your certified copy is ready'),
            _benefit('Get updates on this case for 12 months'),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹4000',
                    style: AppTypography.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xffefc9d8),
                    ).copyWith(decoration: TextDecoration.lineThrough),
                  ),
                  Text(
                    '₹1500',
                    style: AppTypography.inter(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 36),
      _actions(primaryLabel: 'Make Payment', onPrimary: _startPayment),
    ],
  );

  Widget _processing() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(
        'Payment Processing!',
        Icons.info_rounded,
        const Color(0xffd6870b),
        dismissible: true,
      ),
      const SizedBox(height: 17),
      Text(
        "If the amount has been deducted but your plan isn't\nactive yet, don't worry — sometimes it takes a few\nminutes to reflect.",
        style: AppTypography.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textDarkGrey,
        ).copyWith(height: 1.45),
      ),
      const SizedBox(height: 20),
      Text(
        'We’ll notify you of the status within 1 hour.',
        style: AppTypography.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textDarkValue,
        ),
      ),
      const SizedBox(height: 16),
      _receipt(),
      const SizedBox(height: 24),
      _actions(primaryLabel: 'Sign Document', onPrimary: _continueToSigning),
    ],
  );

  Widget _success() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title('Payment Success', Icons.check_rounded, AppColors.successGreen),
      const SizedBox(height: 20),
      _receipt(),
      const SizedBox(height: 24),
      _actions(primaryLabel: 'Sign Document', onPrimary: _continueToSigning),
    ],
  );

  Widget _title(
    String label,
    IconData icon,
    Color iconColor, {
    bool dismissible = false,
  }) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      const SizedBox(width: 12),
      Text(
        label,
        style: AppTypography.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textDarkValue,
        ),
      ),
      const Spacer(),
      if (dismissible)
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.cancel_rounded,
            color: Color(0xff250719),
            size: 21,
          ),
        ),
    ],
  );

  Widget _benefit(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      '+  $text',
      style: AppTypography.inter(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ).copyWith(height: 1.35),
    ),
  );

  Widget _receipt() => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
    decoration: BoxDecoration(
      color: const Color(0xfff4f4f4),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Column(
      children: [
        _receiptRow('References Number', widget.request.referenceNumber),
        _receiptRow('Date', 'Mar 22, 2025'),
        _receiptRow('Time', '07:80 AM'),
        _receiptRow('Payment Method', 'Credit Card'),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 11),
          child: Divider(height: 1, color: Color(0xff210d1a), thickness: .8),
        ),
        _receiptRow('Amount', 'INR 1,000.00', amount: true),
      ],
    ),
  );

  Widget _receiptRow(String label, String value, {bool amount = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Text(
              label,
              style: AppTypography.inter(
                fontSize: amount ? 12 : 11,
                fontWeight: amount ? FontWeight.w700 : FontWeight.w500,
                color: amount ? AppColors.textDarkValue : AppColors.textGrey,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: AppTypography.inter(
                fontSize: amount ? 15 : 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textDarkValue,
              ),
            ),
          ],
        ),
      );

  Widget _actions({
    required String primaryLabel,
    required VoidCallback onPrimary,
  }) => Row(
    children: [
      Expanded(
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: AppTypography.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.headerBurgundy,
            ),
          ),
        ),
      ),
      const SizedBox(width: 13),
      Expanded(
        flex: 2,
        child: SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: onPrimary,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonDarkPurple,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            child: Text(
              primaryLabel,
              style: AppTypography.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
