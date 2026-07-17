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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildSuccessCard(context, title),
                    const SizedBox(height: 16.0),
                    _buildDocumentDetailsCard(title, signatoriesStr),
                    const SizedBox(height: 32.0),
                    _buildBackToDashboardButton(context),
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
    return Container(
      color: AppColors.tabBarBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back, size: 20.0, color: Colors.white),
                const SizedBox(width: 8.0),
                Text(
                  'Back',
                  style: AppTypography.inter(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 6.0,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.phone_in_talk_outlined,
                  size: 14.0,
                  color: Colors.white,
                ),
                const SizedBox(width: 6.0),
                Text(
                  'Need Help?',
                  style: AppTypography.inter(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context, String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder, width: 1.0),
      ),
      child: Column(
        children: [
          Container(
            width: 50.0,
            height: 50.0,
            decoration: const BoxDecoration(
              color: AppColors.successGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 28.0, color: Colors.white),
          ),
          const SizedBox(height: 16.0),
          Text(
            'Document sent to client',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: AppColors.textDarkValue,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Petition sent to client for payment and eSign, they’ll get a secure link',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            'or',
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'You can share it directly below.',
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 16.0),
          OutlinedButton.icon(
            onPressed: () => _shareDocumentLink(context, title),
            icon: const Icon(
              Icons.share_outlined,
              size: 16.0,
              color: AppColors.buttonDarkPurple,
            ),
            label: Text(
              'Share',
              style: AppTypography.inter(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonDarkPurple,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: AppColors.buttonDarkPurple,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentDetailsCard(String title, String signatories) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(11.0),
                topRight: Radius.circular(11.0),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32.0,
                  height: 38.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Center(
                          child: Icon(
                            Icons.picture_as_pdf,
                            size: 16.0,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: 10.0,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(3.0),
                            bottomRight: Radius.circular(3.0),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'PDF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 6.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.inter(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surfaceWhite,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.more_vert,
                  color: AppColors.surfaceWhite,
                  size: 20.0,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardRow(
                  'Type',
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F5),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_offer_outlined,
                          size: 14.0,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'Document',
                          style: AppTypography.inter(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDarkValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
                _buildCardRow(
                  'To Be Signed By',
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F5),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Text(
                      signatories,
                      style: AppTypography.inter(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDarkValue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
                _buildCardRow(
                  'Status',
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E6),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info,
                          size: 14.0,
                          color: Color(0xFFC27605),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'Pending',
                          style: AppTypography.inter(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFC27605),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(String label, Widget pill) {
    return Row(
      children: [
        SizedBox(
          width: 120.0,
          child: Text(
            label,
            style: AppTypography.inter(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
        ),
        pill,
      ],
    );
  }

  Widget _buildBackToDashboardButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.0,
      child: ElevatedButton(
        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonDarkPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          elevation: 0.0,
        ),
        child: Text(
          'Back To Dashboard',
          style: AppTypography.inter(
            fontSize: 14.0,
            fontWeight: FontWeight.w700,
            color: AppColors.surfaceWhite,
          ),
        ),
      ),
    );
  }
}
