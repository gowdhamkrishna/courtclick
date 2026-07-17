import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import '../creator/signatory_details_screen.dart';
import '../signer/invitation_details_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _activeTab = 'All';
  String _statusFilter = 'Signed';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final filteredRequests = state.allRequests.where((req) {
      if (_activeTab == 'Drafts') {
        return req.status == 'Draft';
      }
      if (_activeTab == 'eSign Requests') {
        return req.status == 'Pending';
      }
      return req.status.toLowerCase() == _statusFilter.toLowerCase();
    }).toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: _buildMoreOptionsDrawer(context),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.tabBarBackground,
              child: Column(
                children: [
                  _buildHeader(),
                  _buildStatusFilters(),
                ],
              ),
            ),
            Expanded(
              child: filteredRequests.isEmpty
                  ? _buildEmptyState(context)
                  : _buildRequestList(filteredRequests),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 4.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            child: const Icon(
              Icons.arrow_back,
              size: 24.0,
              color: AppColors.surfaceWhite,
            ),
          ),
          const SizedBox(width: 12.0),
          Text(
            'eSign History',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.surfaceWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(AppStateData state) {
    final pendingCount = state.allRequests
        .where((r) => r.status == 'Pending')
        .length;
    final draftCount = state.allRequests
        .where((r) => r.status == 'Draft')
        .length;

    return Container(
      height: 41.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.tabBarBackground,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        children: [
          _buildTabItem('All', 'All'),
          _buildTabItem('Drafts', 'Drafts ($draftCount)'),
          _buildTabItem('eSign Requests', 'eSign Requests ($pendingCount)'),
        ],
      ),
    );
  }

  Widget _buildTabItem(String value, String label) {
    final isActive = _activeTab == value;
    Color bg = Colors.transparent;
    Color fg = AppColors.accentLavender;
    if (isActive) {
      if (value == 'All') {
        bg = AppColors.activeTabAll;
        fg = AppColors.textLightPurple;
      } else if (value == 'Drafts') {
        bg = AppColors.activeTabAll;
        fg = AppColors.textLightPurple;
      } else {
        bg = AppColors.esignRequestsBackground;
        fg = AppColors.textLightPurple;
      }
    } else {
      bg = AppColors.textLightPurple;
      fg = AppColors.accentLavender;
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = value;
          });
        },
        child: Container(
          height: 25.0,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4.0),
          ),
          child: Text(
            label,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters() {
    final state = ref.watch(appStateProvider);
    final pendingCount = state.allRequests
        .where((r) => r.status == 'Pending')
        .length;
    final signedCount = state.allRequests
        .where((r) => r.status == 'Signed')
        .length;
    final failedCount = state.allRequests
        .where((r) => r.status == 'Failed')
        .length;

    return Container(
      color: AppColors.tabBarBackground,
      height: 49.0,
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
      child: Row(
        children: [
          _buildFilterItem('Pending', 'Pending $pendingCount'),
          const SizedBox(width: 12.0),
          _buildFilterItem('Signed', 'Signed $signedCount'),
          const SizedBox(width: 12.0),
          _buildFilterItem('Failed', 'Failed $failedCount'),
        ],
      ),
    );
  }

  Widget _buildFilterItem(String value, String label) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.statusFilterActiveBackground
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6.0),
        ),
        child: Text(
          label,
          style: AppTypography.inter(
            fontSize: 12.0,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            color: isActive ? AppColors.textLightPurple : AppColors.textGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.0,
            height: 80.0,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(40.0),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentLavender.withOpacity(0.2),
                  blurRadius: 10.0,
                  offset: const Offset(0.0, 4.0),
                ),
              ],
            ),
            child: const Icon(
              Icons.draw_outlined,
              size: 40.0,
              color: AppColors.accentLavender,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'You haven’t signed or sent any documents yet.',
            textAlign: TextAlign.center,
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'Start by uploading a petition or vakalat for eSign.',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textDarkGrey,
            ),
          ),
          const SizedBox(height: 32.0),
          _buildAddCaseButton(context),
        ],
      ),
    );
  }

  Widget _buildAddCaseButton(BuildContext context) {
    return InkWell(
      onTap: () {
        ref.read(appStateProvider.notifier).resetDraft();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const SignatoryDetailsScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(24.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4.0),
              decoration: const BoxDecoration(
                color: AppColors.highlightOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                size: 16.0,
                color: AppColors.surfaceWhite,
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              'Add Case',
              style: AppTypography.inter(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: AppColors.surfaceWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestList(List<DocumentRequest> requests) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: requests.length + 1,
      itemBuilder: (context, index) {
        if (index == requests.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 32.0),
            child: Center(child: _buildAddCaseButton(context)),
          );
        }
        final request = requests[index];
        return _buildRequestCard(context, request);
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, DocumentRequest request) {
    final isPending = request.status == 'Pending';
    final isSigned = request.status == 'Signed';
    final isFailed = request.status == 'Failed';
    final requests = ref.watch(appStateProvider).allRequests;
    final isFirstCard = requests.indexOf(request) == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header with Black/Dark Background
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // Styled PDF Badge (Red container with PDF text inside)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: Text(
                        'PDF',
                        style: AppTypography.inter(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w900,
                          color: AppColors.surfaceWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Text(
                      request.title,
                      style: AppTypography.inter(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surfaceWhite,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.more_vert,
                  color: AppColors.surfaceWhite,
                  size: 20.0,
                ),
              ],
            ),
          ),
          // Card Body
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardRow('Type', _buildTypePill(request.type)),
                _buildCardRow('Initiated By', _buildInitiatedByPill(request.initiatorName)),
                _buildCardRow(
                  isSigned ? 'Date Signed' : 'Date Signed', // matching figma mockup "Date Signed" for all
                  _buildDatePill(isSigned ? request.dateSigned : '--/--/----'),
                ),
                _buildCardRow('Status', _buildStatusPill(request.status)),
                const SizedBox(height: 16.0),
                
                // Action Buttons
                if (isPending) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(appStateProvider.notifier).setActiveRequest(request);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InvitationDetailsScreen(request: request),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.buttonDarkPurple),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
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
                  if (isFirstCard) ...[
                    const SizedBox(height: 12.0),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          ref.read(appStateProvider.notifier).setActiveRequest(request);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InvitationDetailsScreen(request: request),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonDarkPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          elevation: 0.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.edit_note, size: 18.0, color: AppColors.surfaceWhite),
                            const SizedBox(width: 6.0),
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
                  ],
                ] else if (isSigned) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(appStateProvider.notifier).setActiveRequest(request);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InvitationDetailsScreen(request: request),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.buttonDarkPurple),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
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
                  const SizedBox(height: 12.0),
                  SizedBox(
                    width: double.infinity,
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
                        backgroundColor: AppColors.successGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        elevation: 0.0,
                      ),
                      child: Text(
                        'Download Copy',
                        style: AppTypography.inter(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.surfaceWhite,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(appStateProvider.notifier).setActiveRequest(request);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InvitationDetailsScreen(request: request),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.buttonDarkPurple),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(String label, Widget pill) {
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
          pill,
        ],
      ),
    );
  }

  Widget _buildTypePill(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.containerFill,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_offer_outlined, size: 12.0, color: AppColors.textDarkValue),
          const SizedBox(width: 4.0),
          Text(
            type,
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

  Widget _buildInitiatedByPill(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.containerFill,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.network(
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=80',
              width: 16.0,
              height: 16.0,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const Icon(Icons.account_circle, size: 16.0, color: AppColors.textGrey),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            name,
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

  Widget _buildDatePill(String date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.containerFill,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_outlined, size: 12.0, color: AppColors.textDarkValue),
          const SizedBox(width: 4.0),
          Text(
            date,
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

  Widget _buildStatusPill(String status) {
    Color bg = const Color(0xFFFFF5E7);
    Color fg = const Color(0xFFC27605);
    IconData icon = Icons.info_outline;

    if (status == 'Signed') {
      bg = const Color(0xFFE1EEE5);
      fg = AppColors.successGreen;
      icon = Icons.check_circle_outline;
    } else if (status == 'Failed') {
      bg = const Color(0xFFF0E6E6);
      fg = const Color(0xFFEF0A0A);
      icon = Icons.error_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.0, color: fg),
          const SizedBox(width: 4.0),
          Text(
            status,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreOptionsDrawer(BuildContext context) {
    return Drawer(
      width: 280.0,
      backgroundColor: AppColors.surfaceWhite,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'More Options',
                    style: AppTypography.urbanist(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.primaryDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.dividerGrey, height: 1.0),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                children: [
                  _buildDrawerItem(Icons.dashboard_outlined, 'Live board'),
                  _buildDrawerItem(
                    Icons.draw_outlined,
                    'eSign',
                    isActive: true,
                  ),
                  _buildDrawerItem(
                    Icons.credit_card_outlined,
                    'Plans & Pricing',
                  ),
                  _buildDrawerItem(Icons.security_outlined, 'Security'),
                  _buildDrawerItem(Icons.settings_outlined, 'Settings'),
                  _buildDrawerItem(Icons.support_agent_outlined, 'Support'),
                  _buildDrawerItem(Icons.gavel_outlined, 'Legal'),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Go Pro Plus',
                    style: AppTypography.urbanist(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    '“More features for you”',
                    style: AppTypography.inter(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textLightPurple,
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentBurgundy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      elevation: 0.0,
                    ),
                    child: Text(
                      'View Plans',
                      style: AppTypography.inter(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.surfaceWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  'Log Out',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title, {
    bool isActive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.accentBurgundy : AppColors.textGrey,
      ),
      title: Text(
        title,
        style: AppTypography.inter(
          fontSize: 14.0,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive ? AppColors.accentBurgundy : AppColors.primaryDark,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
      },
    );
  }
}
