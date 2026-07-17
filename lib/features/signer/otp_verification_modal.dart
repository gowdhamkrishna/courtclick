import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'signer_success_modal.dart';

class OtpVerificationModal extends ConsumerStatefulWidget {
  const OtpVerificationModal({super.key, required this.request});
  final DocumentRequest request;
  @override
  ConsumerState<OtpVerificationModal> createState() =>
      _OtpVerificationModalState();
}

class _OtpVerificationModalState extends ConsumerState<OtpVerificationModal> {
  final _controllers = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());
  bool _hasError = false;
  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _confirm() {
    if (_controllers.any((controller) => controller.text.isEmpty)) {
      setState(() => _hasError = true);
      return;
    }
    ref.read(appStateProvider.notifier).setOtpVerified(true);
    Navigator.pop(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SignerSuccessModal(request: widget.request),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    padding: EdgeInsets.only(
      left: 16,
      right: 16,
      top: 32,
      bottom: MediaQuery.of(context).viewInsets.bottom + 24,
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OTP Verification',
            style: AppTypography.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDarkValue,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'OTP sent to your Aadhar linked mobile number',
            style: AppTypography.inter(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textDarkGrey,
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Enter OTP',
            style: AppTypography.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, _cell),
          ),
          if (_hasError)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                'Please enter the full OTP code',
                style: AppTypography.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xffd42d2d),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  'Didn’t receive a code?',
                  style: AppTypography.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGrey,
                  ),
                ),
                GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('OTP code resent successfully.'),
                    ),
                  ),
                  child: Text(
                    'Resend code',
                    style: AppTypography.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headerBurgundy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonDarkPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: Text(
                'Confirm',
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
  Widget _cell(int index) => SizedBox(
    width: 56,
    height: 42,
    child: TextField(
      controller: _controllers[index],
      focusNode: _focusNodes[index],
      maxLength: 1,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      style: AppTypography.inter(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textDarkValue,
      ),
      decoration: InputDecoration(
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(vertical: 9),
        filled: true,
        fillColor: const Color(0xfffdfdfd),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xffdecdd6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xffdecdd6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.headerBurgundy),
        ),
      ),
      onChanged: (value) {
        if (value.isNotEmpty && index < 3) {
          _focusNodes[index + 1].requestFocus();
        }
      },
    ),
  );
}
