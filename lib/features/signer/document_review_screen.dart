import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'payment_bottom_sheet.dart';

class DocumentReviewScreen extends ConsumerWidget {
  final DocumentRequest request;
  final bool isReadOnly;

  const DocumentReviewScreen({
    Key? key,
    required this.request,
    required this.isReadOnly,
  }) : super(key: key);

  void _openPaymentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentBottomSheet(request: request),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16.0),
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: AppColors.containerBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 4.0,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDocumentTitleHeader(),
                      const SizedBox(height: 16.0),
                      _buildSectionHeader('Parties Involved'),
                      _buildMetaRow(
                        'Applicant / Petitioner',
                        request.initiatorName,
                      ),
                      _buildMetaRow(
                        'Respondent(s)',
                        'State Bank of India, Ernakulam',
                      ),
                      const SizedBox(height: 16.0),
                      _buildSectionHeader('Vakalatnama Appointment'),
                      Text(
                        'I/We, _____________________, the above-named party, do hereby appoint and retain Akhil Suresh (K/576/2016) as Advocates to appear and act on my/our behalf in the above petition/application and all related proceedings. This includes execution of decrees or orders, interlocutory applications, appeals, and to collect documents or funds due.',
                        style: AppTypography.inter(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textDarkGrey,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      Text(
                        'The address for services of all notices and process is that of the counsel at office: 64/3662, Nilavareth Lane, Azad Road, Kaloor, Ernakulam – 682017',
                        style: AppTypography.inter(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textDarkGrey,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      _buildSectionHeader('Witness Statement'),
                      Text(
                        'I certify that the contents of this Vakalatnama were read out and explained to the executant, who fully understood and signed in my presence.',
                        style: AppTypography.inter(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textDarkGrey,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      _buildSectionHeader('Signed & Accepted by Advocates'),
                      Text(
                        'Akhil Suresh (K/576/2016)',
                        style: AppTypography.inter(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 32.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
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
          ),
          Text(
            request.type == 'Petition' ? 'IA//KOB/202' : 'Vakalatnama',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          if (!isReadOnly)
            ElevatedButton(
              onPressed: () => _openPaymentBottomSheet(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonDarkPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                elevation: 0.0,
              ),
              child: Text(
                'Proceed',
                style: AppTypography.inter(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: AppColors.surfaceWhite,
                ),
              ),
            )
          else
            const SizedBox(width: 48.0),
        ],
      ),
    );
  }

  Widget _buildDocumentTitleHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          request.title,
          style: AppTypography.urbanist(
            fontSize: 16.0,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          'CP//KOB/202',
          style: AppTypography.inter(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            color: AppColors.textGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.urbanist(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBurgundy,
            ),
          ),
          const SizedBox(height: 2.0),
          Container(height: 1.5, width: 40.0, color: AppColors.accentBurgundy),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.inter(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
