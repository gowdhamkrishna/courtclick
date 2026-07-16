import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'otp_verification_modal.dart';

class AadhaarVerificationModal extends ConsumerStatefulWidget {
  final DocumentRequest request;

  const AadhaarVerificationModal({Key? key, required this.request})
    : super(key: key);

  @override
  ConsumerState<AadhaarVerificationModal> createState() =>
      _AadhaarVerificationModalState();
}

class _AadhaarVerificationModalState
    extends ConsumerState<AadhaarVerificationModal> {
  final _field1Controller = TextEditingController();
  final _field2Controller = TextEditingController();
  final _field3Controller = TextEditingController();

  final _focusNode1 = FocusNode();
  final _focusNode2 = FocusNode();
  final _focusNode3 = FocusNode();

  bool _hasError = false;

  @override
  void dispose() {
    _field1Controller.dispose();
    _field2Controller.dispose();
    _field3Controller.dispose();
    _focusNode1.dispose();
    _focusNode2.dispose();
    _focusNode3.dispose();
    super.dispose();
  }

  void _verifyAadhaar() {
    final block1 = _field1Controller.text;
    final block2 = _field2Controller.text;
    final block3 = _field3Controller.text;

    if (block1.length != 4 || block2.length != 4 || block3.length != 4) {
      setState(() {
        _hasError = true;
      });
      return;
    }

    setState(() {
      _hasError = false;
    });

    ref.read(appStateProvider.notifier).setAadhaarVerified(true);

    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OtpVerificationModal(request: widget.request),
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
            'Verify your Aadhaar',
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            'Please enter your Aadhaar — this is a mandatory process.',
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textDarkGrey,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'Aadhaar Number *',
            style: AppTypography.helveticaNeue(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDigitBlock(
                _field1Controller,
                _focusNode1,
                _focusNode2,
                null,
              ),
              _buildDigitBlock(
                _field2Controller,
                _focusNode2,
                _focusNode3,
                _focusNode1,
              ),
              _buildDigitBlock(
                _field3Controller,
                _focusNode3,
                null,
                _focusNode2,
              ),
            ],
          ),
          if (_hasError) ...[
            const SizedBox(height: 8.0),
            Text(
              'Aadhaar number must contain 12 digits',
              style: AppTypography.inter(
                fontSize: 12.0,
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
          ],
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
                  onPressed: _verifyAadhaar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonDarkPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Verify',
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

  Widget _buildDigitBlock(
    TextEditingController controller,
    FocusNode focusNode,
    FocusNode? nextFocus,
    FocusNode? prevFocus,
  ) {
    return Container(
      width: 96.0,
      height: 48.0,
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 4,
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
          if (value.length == 4 && nextFocus != null) {
            nextFocus.requestFocus();
          }
          if (value.isEmpty && prevFocus != null) {
            prevFocus.requestFocus();
          }
        },
      ),
    );
  }
}
