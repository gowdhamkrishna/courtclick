import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'signer_success_modal.dart';

class OtpVerificationModal extends ConsumerStatefulWidget {
  final DocumentRequest request;

  const OtpVerificationModal({Key? key, required this.request})
    : super(key: key);

  @override
  ConsumerState<OtpVerificationModal> createState() =>
      _OtpVerificationModalState();
}

class _OtpVerificationModalState extends ConsumerState<OtpVerificationModal> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _countdownSeconds = 30;
  Timer? _timer;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _countdownSeconds = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 0) {
        setState(() {
          _countdownSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  void _resendCode() {
    if (_countdownSeconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP code resent successfully.')),
      );
      _startTimer();
    }
  }

  void _confirmOtp() {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length != 6) {
      setState(() {
        _hasError = true;
      });
      return;
    }

    setState(() {
      _hasError = false;
    });

    ref.read(appStateProvider.notifier).setOtpVerified(true);

    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SignerSuccessModal(request: widget.request),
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
          Text(
            'OTP Verification',
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            'OTP sent to your Aadhar linked mobile number',
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textDarkGrey,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'Enter OTP',
            style: AppTypography.helveticaNeue(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) => _buildOtpCell(index)),
          ),
          if (_hasError) ...[
            const SizedBox(height: 8.0),
            Text(
              'Please enter the full 6-digit OTP code',
              style: AppTypography.inter(
                fontSize: 12.0,
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
          ],
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Didn’t receive a code?',
                style: AppTypography.inter(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textGrey,
                ),
              ),
              GestureDetector(
                onTap: _resendCode,
                child: Text(
                  _countdownSeconds > 0
                      ? 'Resend code in ${_countdownSeconds}s'
                      : 'Resend code',
                  style: AppTypography.inter(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: _countdownSeconds > 0
                        ? AppColors.textGrey
                        : AppColors.otpResendDark,
                  ),
                ),
              ),
            ],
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
                  onPressed: _confirmOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonDarkPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Confirm',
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
      ),
    );
  }

  Widget _buildOtpCell(int index) {
    return Container(
      width: 44.0,
      height: 48.0,
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        maxLength: 1,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: AppTypography.urbanist(
          fontSize: 16.0,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 4.0),
        ),
        onChanged: (value) {
          if (value.isNotEmpty) {
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else {
              _focusNodes[index].unfocus();
            }
          } else {
            if (index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
          }
        },
      ),
    );
  }
}
