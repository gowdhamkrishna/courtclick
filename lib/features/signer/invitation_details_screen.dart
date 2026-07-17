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
    final isFailed = currentRequest.status == 'Failed';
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
                    Text(
                      'You’ve been invited to e-Sign',
                      style: AppTypography.urbanist(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDarkValue,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Review and e-sign your document securely with Court Click.',
                      style: AppTypography.inter(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    _buildDetailsCard(
                      context,
                      ref,
                      currentRequest,
                      signatoriesStr,
                      isPending,
                      isSigned,
                      isFailed,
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
    return Container(
      color: AppColors.tabBarBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
        ],
      ),
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    WidgetRef ref,
    DocumentRequest req,
    String signatories,
    bool isPending,
    bool isSigned,
    bool isFailed,
  ) {
    Color statusPillBg = const Color(0xFFFFF3E6);
    Color statusPillFg = const Color(0xFFC27605);
    IconData statusIcon = Icons.info;

    if (isSigned) {
      statusPillBg = const Color(0xFFE8F5E9);
      statusPillFg = const Color(0xFF23A26D);
      statusIcon = Icons.check_circle;
    } else if (isFailed) {
      statusPillBg = const Color(0xFFFFEBEE);
      statusPillFg = Colors.red;
      statusIcon = Icons.cancel;
    }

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
                    req.title,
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
                          req.type,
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
                  'Initiated By',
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
                        ClipOval(
                          child: Image.network(
                            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=64&h=64&q=80',
                            width: 18.0,
                            height: 18.0,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => const Icon(
                              Icons.person,
                              size: 14.0,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          req.initiatorName,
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
                  'Date Signed',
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
                          Icons.calendar_today_outlined,
                          size: 14.0,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          req.dateSigned,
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
                  'Status',
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    decoration: BoxDecoration(
                      color: statusPillBg,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14.0, color: statusPillFg),
                        const SizedBox(width: 6.0),
                        Text(
                          req.status,
                          style: AppTypography.inter(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: statusPillFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),
                if (!isSigned) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 44.0,
                    child: OutlinedButton(
                      onPressed: () {
                        ref
                            .read(appStateProvider.notifier)
                            .setActiveRequest(req);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DocumentReviewScreen(
                              request: req,
                              isReadOnly: true,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.buttonDarkPurple,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Text(
                        'View Petition',
                        style: AppTypography.inter(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.buttonDarkPurple,
                        ),
                      ),
                    ),
                  ),
                ],
                if (isPending) ...[
                  const SizedBox(height: 12.0),
                  SizedBox(
                    width: double.infinity,
                    height: 44.0,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(appStateProvider.notifier)
                            .setActiveRequest(req);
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
                        backgroundColor: AppColors.buttonDarkPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        elevation: 0.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.draw_outlined,
                            size: 16.0,
                            color: AppColors.surfaceWhite,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            'Sign Document',
                            style: AppTypography.inter(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (isSigned) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 44.0,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Downloading document PDF...'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonDarkPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        elevation: 0.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.download_outlined,
                            size: 16.0,
                            color: AppColors.surfaceWhite,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            'Download Copy',
                            style: AppTypography.inter(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
}
