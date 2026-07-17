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
  int _currentTabIndex = 2;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final pendingCount = state.allRequests
        .where((r) => r.status == 'Pending')
        .length;

    Widget bodyContent;
    if (_currentTabIndex == 2) {
      final filteredRequests = state.allRequests.where((req) {
        if (_activeTab == 'Drafts') {
          return req.status == 'Draft';
        }
        if (_activeTab == 'eSign Requests') {
          return req.status == 'Pending';
        }
        return req.status.toLowerCase() == _statusFilter.toLowerCase();
      }).toList();

      bodyContent = Column(
        children: [
          _buildHeader(),
          _buildTabSelector(state),
          _buildStatusFilters(),
          Expanded(
            child: filteredRequests.isEmpty
                ? _buildEmptyState(context)
                : _buildRequestList(filteredRequests),
          ),
        ],
      );
    } else if (_currentTabIndex == 4) {
      bodyContent = _buildMoreOptionsContent();
    } else {
      String tabName = 'Timer';
      if (_currentTabIndex == 1) tabName = 'Docs';
      if (_currentTabIndex == 3) tabName = 'Lists';
      bodyContent = _buildMockTabContent(tabName);
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _currentTabIndex == 4
          ? AppColors.primaryDark
          : AppColors.background,
      body: SafeArea(child: bodyContent),
      bottomNavigationBar: _buildBottomNavigationBar(pendingCount),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
          Text(
            'eSign',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.search,
                  size: 22.0,
                  color: AppColors.primaryDark,
                ),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 16.0),
              IconButton(
                icon: const Icon(
                  Icons.menu,
                  size: 22.0,
                  color: AppColors.primaryDark,
                ),
                onPressed: () {
                  setState(() {
                    _currentTabIndex = 4;
                  });
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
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
    if (_activeTab != 'All') return const SizedBox.shrink();

    final state = ref.watch(appStateProvider);
    final signedCount = state.allRequests
        .where((r) => r.status == 'Signed')
        .length;
    final pendingCount = state.allRequests
        .where((r) => r.status == 'Pending')
        .length;
    final failedCount = state.allRequests
        .where((r) => r.status == 'Failed')
        .length;

    return Container(
      height: 49.0,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildFilterItem('Signed', 'Signed ($signedCount)'),
          _buildFilterItem('Pending', 'Pending ($pendingCount)'),
          _buildFilterItem('Failed', 'Failed ($failedCount)'),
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
        return _buildRequestCard(context, request, index);
      },
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    DocumentRequest request,
    int index,
  ) {
    final isPending = request.status == 'Pending';
    final isSigned = request.status == 'Signed';
    final isFailed = request.status == 'Failed';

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
      margin: const EdgeInsets.only(bottom: 16.0),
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
                    request.title,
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
                          request.type,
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
                          request.initiatorName,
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
                          request.dateSigned,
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
                          request.status,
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
                            .setActiveRequest(request);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InvitationDetailsScreen(request: request),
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
                if (isPending && index == 0) ...[
                  const SizedBox(height: 12.0),
                  SizedBox(
                    width: double.infinity,
                    height: 44.0,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(appStateProvider.notifier)
                            .setActiveRequest(request);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InvitationDetailsScreen(request: request),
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

  Widget _buildBottomNavigationBar(int pendingCount) {
    return Container(
      height: 64.0,
      decoration: const BoxDecoration(
        color: Color(0xFF11060C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildBottomTabItem(0, Icons.access_time, 'Timer'),
          _buildBottomTabItem(1, Icons.description_outlined, 'Docs'),
          _buildBottomTabItem(
            2,
            Icons.rate_review_outlined,
            'eSign',
            showBadge: true,
            badgeCount: pendingCount,
          ),
          _buildBottomTabItem(3, Icons.format_list_bulleted, 'Lists'),
          _buildBottomTabItem(4, Icons.more_horiz, 'More'),
        ],
      ),
    );
  }

  Widget _buildBottomTabItem(
    int index,
    IconData icon,
    String label, {
    bool showBadge = false,
    int badgeCount = 0,
  }) {
    final isActive = _currentTabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTabIndex = index;
        });
      },
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: isActive
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF50223C),
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 18.0),
                    const SizedBox(width: 6.0),
                    Text(
                      label,
                      style: AppTypography.inter(
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: Colors.white.withOpacity(0.5), size: 22.0),
                  if (showBadge && badgeCount > 0)
                    Positioned(
                      right: -6.0,
                      top: -6.0,
                      child: Container(
                        padding: const EdgeInsets.all(4.0),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD67252),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 7.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildMockTabContent(String tabName) {
    return Center(
      child: Text(
        '$tabName Content Placeholder',
        style: AppTypography.inter(
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _buildMoreOptionsContent() {
    return Column(
      children: [
        _buildMoreOptionsHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 16.0),
                _buildMoreOptionItem(
                  Icons.dashboard_customize_outlined,
                  'Live board',
                ),
                _buildMoreOptionItem(Icons.draw_outlined, 'eSign'),
                _buildMoreOptionItem(
                  Icons.credit_card_outlined,
                  'Plans & Pricing',
                ),
                _buildMoreOptionItem(Icons.security_outlined, 'Security'),
                _buildMoreOptionItem(Icons.settings_outlined, 'Settings'),
                _buildMoreOptionItem(
                  Icons.chat_bubble_outline_outlined,
                  'Support',
                ),
                _buildMoreOptionItem(Icons.gavel_outlined, 'Legal'),
                const SizedBox(height: 16.0),
                _buildGoProPlusBanner(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMoreOptionsHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1F0D19), Color(0xFF3A162B)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _currentTabIndex = 2;
              });
            },
            child: const Icon(
              Icons.chevron_left,
              size: 28.0,
              color: Colors.white,
            ),
          ),
          Text(
            'More Options',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _currentTabIndex = 2;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.logout, size: 14.0, color: Colors.white),
                  const SizedBox(width: 6.0),
                  Text(
                    'Log Out',
                    style: AppTypography.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreOptionItem(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF220D1A),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 20.0),
        title: Text(
          title,
          style: AppTypography.inter(
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.white,
          size: 20.0,
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildGoProPlusBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        gradient: const LinearGradient(
          colors: [Color(0xFFE57C58), Color(0xFFAC5D95)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.diamond_outlined,
              size: 20.0,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12.0),
          Text(
            'Go Pro Plus',
            style: AppTypography.urbanist(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F0D19),
              shape: const StadiumBorder(),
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
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
