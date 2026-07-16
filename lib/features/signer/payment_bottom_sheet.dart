import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'aadhaar_verification_modal.dart';

class PaymentBottomSheet extends ConsumerStatefulWidget {
  final DocumentRequest request;

  const PaymentBottomSheet({Key? key, required this.request}) : super(key: key);

  @override
  ConsumerState<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends ConsumerState<PaymentBottomSheet> {
  String _currentStep = 'choose';
  String _selectedTier = '₹4000';

  void _startPaymentProcess() async {
    setState(() {
      _currentStep = 'processing';
    });

    ref.read(appStateProvider.notifier).updatePaymentStatus('processing');

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _currentStep = 'success';
      });
      ref.read(appStateProvider.notifier).updatePaymentStatus('success');
    }
  }

  void _navigateToAadhaar(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AadhaarVerificationModal(request: widget.request),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      padding: EdgeInsets.only(
        left: 24.0,
        right: 24.0,
        top: 8.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50.0,
              height: 2.0,
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              color: AppColors.accentLavender,
            ),
          ),
          const SizedBox(height: 12.0),
          if (_currentStep == 'choose')
            _buildChooseStep(context)
          else if (_currentStep == 'processing')
            _buildProcessingStep()
          else if (_currentStep == 'success')
            _buildSuccessStep(context),
        ],
      ),
    );
  }

  Widget _buildChooseStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Required!',
          style: AppTypography.urbanist(
            fontSize: 20.0,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 12.0),
        Text(
          'To sign this document digitally, we’ll redirect you to Digio (a licensed eSign provider). A secure OTP will be sent to your Aadhaar-linked mobile number.',
          style: AppTypography.inter(
            fontSize: 12.0,
            fontWeight: FontWeight.w400,
            color: AppColors.textDarkGrey,
          ),
        ),
        const SizedBox(height: 20.0),
        _buildTierOption(
          '₹4000',
          'Get updates when your certified copy is ready',
          'Get updates on this case for 12 months',
        ),
        const SizedBox(height: 12.0),
        _buildTierOption(
          '₹1500',
          'Request certified true copy of 01 Judgement',
          'Includes Aadhaar eSign processing fees',
        ),
        const SizedBox(height: 24.0),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.accentBurgundy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                ),
                child: Text(
                  'Cancel',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBurgundy,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: ElevatedButton(
                onPressed: _startPaymentProcess,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonDarkPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  elevation: 0.0,
                ),
                child: Text(
                  'Make Payment',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surfaceWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTierOption(String value, String title, String subtitle) {
    final isSelected = _selectedTier == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTier = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.buttonDarkPurple.withOpacity(0.05)
              : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: isSelected
                ? AppColors.buttonDarkPurple
                : AppColors.containerBorder,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.inter(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDarkValue,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    subtitle,
                    style: AppTypography.inter(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16.0),
            Text(
              value,
              style: AppTypography.urbanist(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: AppColors.accentBurgundy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingStep() {
    final today = DateFormat('MMM dd, yyyy').format(DateTime.now());
    final now = DateFormat('hh:mm a').format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(
              width: 20.0,
              height: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: AppColors.accentBurgundy,
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              'Payment Processing!',
              style: AppTypography.urbanist(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        Text(
          'If the amount has been deducted but your plan isn\'t active yet, don\'t worry — sometimes it takes a few minutes to reflect.',
          style: AppTypography.inter(
            fontSize: 12.0,
            fontWeight: FontWeight.w400,
            color: AppColors.textGrey,
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          'We’ll notify you of the status within 1 hour.',
          style: AppTypography.inter(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 20.0),
        _buildReceiptRow('References Number', widget.request.referenceNumber),
        _buildReceiptRow('Date', today),
        _buildReceiptRow('Time', now),
        _buildReceiptRow('Payment Method', 'Credit Card'),
        _buildReceiptRow(
          'Amount',
          'INR ${_selectedTier.replaceAll('₹', '')}.00',
        ),
        const SizedBox(height: 16.0),
      ],
    );
  }

  Widget _buildSuccessStep(BuildContext context) {
    final today = DateFormat('MMM dd, yyyy').format(DateTime.now());
    final now = DateFormat('hh:mm a').format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: AppColors.successGreen,
              size: 24.0,
            ),
            const SizedBox(width: 12.0),
            Text(
              'Payment Success',
              style: AppTypography.urbanist(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20.0),
        _buildReceiptRow('References Number', widget.request.referenceNumber),
        _buildReceiptRow('Date', today),
        _buildReceiptRow('Time', now),
        _buildReceiptRow('Payment Method', 'Credit Card'),
        _buildReceiptRow(
          'Amount',
          'INR ${_selectedTier.replaceAll('₹', '')}.00',
        ),
        const SizedBox(height: 24.0),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.accentBurgundy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                ),
                child: Text(
                  'Cancel',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBurgundy,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _navigateToAadhaar(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonDarkPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  elevation: 0.0,
                ),
                child: Text(
                  'Sign Document',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surfaceWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          Text(
            value,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkValue,
            ),
          ),
        ],
      ),
    );
  }
}
