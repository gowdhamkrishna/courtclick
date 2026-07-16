import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'document_review_screen.dart';

class InvitationDetailsScreen extends ConsumerWidget {
  final DocumentRequest request;

  const InvitationDetailsScreen({Key? key, required this.request})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final currentRequest = state.allRequests.firstWhere(
      (r) => r.id == request.id,
      orElse: () => request,
    );

    final isPending = currentRequest.status == 'Pending';
    final isSigned = currentRequest.status == 'Signed';
    final signatoriesStr = currentRequest.signatories
        .map((s) => s.name)
        .join(', ');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isPending) _buildInvitationBanner(),
                    const SizedBox(height: 16.0),
                    _buildDetailsCard(
                      currentRequest,
                      signatoriesStr,
                      isPending,
                      isSigned,
                    ),
                    const SizedBox(height: 32.0),
                    _buildActionButtons(
                      context,
                      ref,
                      currentRequest,
                      isPending,
                      isSigned,
                    ),
                  ],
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
            'Billing dashboard',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 48.0),
        ],
      ),
    );
  }

  Widget _buildInvitationBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You’ve been invited to e-Sign',
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.surfaceWhite,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            'Review and e-sign your document securely with Court Click.',
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textLightPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(
    DocumentRequest req,
    String signatories,
    bool isPending,
    bool isSigned,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: AppColors.containerFill,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32.0),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    req.title,
                    style: AppTypography.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),
          _buildDetailRow('Type', req.type),
          _buildDetailRow('Initiated By', req.initiatorName),
          _buildDetailRow('To Be Signed By', signatories),
          _buildDetailRow(
            isSigned ? 'Date Signed' : 'Date Created',
            isSigned ? req.dateSigned : req.createdDate,
          ),
          _buildDetailRow(
            'Status',
            req.status,
            statusBadge: true,
            isSigned: isSigned,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool statusBadge = false,
    bool isSigned = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: statusBadge
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: isSigned
                            ? AppColors.successGreen.withOpacity(0.1)
                            : AppColors.highlightOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        value,
                        style: AppTypography.inter(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w700,
                          color: isSigned
                              ? AppColors.successGreen
                              : AppColors.highlightOrange,
                        ),
                      ),
                    )
                  : Text(
                      value,
                      style: AppTypography.inter(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                      textAlign: TextAlign.end,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    DocumentRequest req,
    bool isPending,
    bool isSigned,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            onPressed: () {
              ref.read(appStateProvider.notifier).setActiveRequest(req);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      DocumentReviewScreen(request: req, isReadOnly: true),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.accentBurgundy),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14.0),
            ),
            child: Text(
              'View Petition',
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
          flex: 3,
          child: isPending
              ? ElevatedButton(
                  onPressed: () {
                    ref.read(appStateProvider.notifier).setActiveRequest(req);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DocumentReviewScreen(
                          request: req,
                          isReadOnly: false,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBurgundy,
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
                      fontWeight: FontWeight.w600,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                )
              : ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Downloading document PDF...'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Download Copy',
                    style: AppTypography.inter(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
