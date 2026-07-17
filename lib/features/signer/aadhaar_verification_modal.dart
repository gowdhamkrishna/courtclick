import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'otp_verification_modal.dart';

class AadhaarVerificationModal extends ConsumerStatefulWidget {
  const AadhaarVerificationModal({super.key, required this.request});
  final DocumentRequest request;

  @override
  ConsumerState<AadhaarVerificationModal> createState() => _AadhaarVerificationModalState();
}

class _AadhaarVerificationModalState extends ConsumerState<AadhaarVerificationModal> {
  final _controllers = List.generate(3, (_) => TextEditingController());
  final _focusNodes = List.generate(3, (_) => FocusNode());
  bool _hasError = false;

  @override
  void dispose() {
    for (final controller in _controllers) { controller.dispose(); }
    for (final node in _focusNodes) { node.dispose(); }
    super.dispose();
  }

  void _verify() {
    if (_controllers.any((controller) => controller.text.length != 4)) {
      setState(() => _hasError = true);
      return;
    }
    ref.read(appStateProvider.notifier).setAadhaarVerified(true);
    Navigator.pop(context);
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => OtpVerificationModal(request: widget.request));
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    padding: EdgeInsets.only(left: 16, right: 16, top: 32, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
    child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Verify your Aadhaar', style: AppTypography.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDarkValue)),
      const SizedBox(height: 7),
      Text('Please enter your Aadhaar —\nthis is a mandatory process.', style: AppTypography.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textDarkGrey).copyWith(height: 1.45)),
      const SizedBox(height: 36),
      RichText(text: TextSpan(style: AppTypography.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textGrey), children: const [TextSpan(text: 'Aadhaar Number '), TextSpan(text: '*', style: TextStyle(color: Color(0xffd42d2d)))])),
      const SizedBox(height: 8),
      Row(
        children: List.generate(
          3,
          (index) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 2 ? 0 : 6),
              child: _block(index),
            ),
          ),
        ),
      ),
      if (_hasError) Padding(padding: const EdgeInsets.only(top: 7), child: Text('Aadhaar number must contain 12 digits', style: AppTypography.inter(fontSize: 11, fontWeight: FontWeight.w500, color: const Color(0xffd42d2d)))),
      const SizedBox(height: 40),
      SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _verify, style: ElevatedButton.styleFrom(backgroundColor: AppColors.buttonDarkPurple, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7))), child: Text('Verify', style: AppTypography.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)))),
    ])),
  );

  Widget _block(int index) => SizedBox(height: 49, child: TextField(
    controller: _controllers[index], focusNode: _focusNodes[index], maxLength: 4, keyboardType: TextInputType.number, obscureText: true, obscuringCharacter: '•', textAlign: TextAlign.center,
    style: AppTypography.inter(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textGrey),
    decoration: InputDecoration(counterText: '', hintText: '••••', hintStyle: const TextStyle(letterSpacing: 3, color: Color(0xff918a8e)), contentPadding: const EdgeInsets.symmetric(vertical: 12), filled: true, fillColor: const Color(0xfffdfdfd), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xffeadfe5))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xffeadfe5))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.headerBurgundy))),
    onChanged: (value) { if (value.length == 4 && index < 2) _focusNodes[index + 1].requestFocus(); },
  ));
}
