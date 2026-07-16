import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';

class CreatorSuccessScreen extends ConsumerWidget {
  const CreatorSuccessScreen({Key? key}) : super(key: key);

  void _shareDocumentLink(BuildContext context, String title) {
    Share.share(
      'Review and e-Sign your document securely with Court Click: https://courtclick.page.link/sign?doc=$title',
      subject: 'Court Click e-Sign Invitation',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final latestRequest = state.allRequests.isNotEmpty
        ? state.allRequests.first
        : null;
    final title = latestRequest?.title ?? 'Petition Document';
    final signatoriesStr = latestRequest != null
        ? latestRequest.signatories.map((s) => s.name).join(', ')
        : 'Robin D';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16.0),
                    _buildSuccessBadge(),
                    const SizedBox(height: 24.0),
                    Text(
                      'Document sent to client',
                      style: AppTypography.urbanist(
                        fontSize: 20.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Petition sent to client for payment and eSign, they’ll get a secure link',
                      textAlign: TextAlign.center,
                      style: AppTypography.inter(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textDarkGrey,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: AppColors.dividerGrey),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'or',
                            style: AppTypography.inter(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: AppColors.dividerGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      'You can share it directly below.',
                      style: AppTypography.inter(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    _buildShareButton(context, title),
                    const SizedBox(height: 32.0),
                    _buildRequestDetailsCard(title, signatoriesStr),
                    const SizedBox(height: 40.0),
                    _buildBackToDashboardButton(context),
                    const SizedBox(height: 16.0),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Need Help?',
                        style: AppTypography.inter(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentBurgundy,
                        ),
                      ),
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
        children: [
          GestureDetector(
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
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
        ],
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Container(
      width: 72.0,
      height: 72.0,
      decoration: BoxDecoration(
        color: AppColors.successGreen.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_circle_outline,
        size: 40.0,
        color: AppColors.successGreen,
      ),
    );
  }

  Widget _buildShareButton(BuildContext context, String title) {
    return ElevatedButton.icon(
      onPressed: () => _shareDocumentLink(context, title),
      icon: const Icon(
        Icons.share_outlined,
        size: 18.0,
        color: AppColors.surfaceWhite,
      ),
      label: Text(
        'Share',
        style: AppTypography.inter(
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
          color: AppColors.surfaceWhite,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 0.0,
      ),
    );
  }

  Widget _buildRequestDetailsCard(String title, String signatories) {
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
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: AppColors.containerFill,
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24.0),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),
          _buildDetailRow('Type', 'Document'),
          _buildDetailRow('To Be Signed By', signatories),
          _buildDetailRow('Status', 'Pending', statusBadge: true),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool statusBadge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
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
          statusBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.highlightOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Text(
                    value,
                    style: AppTypography.inter(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.highlightOrange,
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
                ),
        ],
      ),
    );
  }

  Widget _buildBackToDashboardButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          elevation: 0.0,
        ),
        child: Text(
          'Back To Dashboard',
          style: AppTypography.inter(
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
            color: AppColors.surfaceWhite,
          ),
        ),
      ),
    );
  }
}
