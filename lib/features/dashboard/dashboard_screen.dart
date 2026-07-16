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
  String _statusFilter = 'Pending';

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
            _buildStatusBar(),
            _buildHeader(),
            _buildTabSelector(state),
            _buildStatusFilters(),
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

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '9:41',
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.signal_cellular_4_bar,
                size: 14.0,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 4.0),
              Icon(Icons.wifi, size: 14.0, color: AppColors.primaryDark),
              const SizedBox(width: 4.0),
              Icon(Icons.battery_std, size: 14.0, color: AppColors.primaryDark),
            ],
          ),
        ],
      ),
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
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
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
      height: 45.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.containerBorder, width: 1.0),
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
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = value;
          });
        },
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? AppColors.accentBurgundy : Colors.transparent,
            borderRadius: BorderRadius.circular(7.0),
          ),
          child: Text(
            label,
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.surfaceWhite : AppColors.textGrey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters() {
    if (_activeTab != 'All') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFilterItem('Pending'),
          _buildFilterItem('Failed'),
          _buildFilterItem('Signed'),
        ],
      ),
    );
  }

  Widget _buildFilterItem(String status) {
    final isActive = _statusFilter == status;
    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = status;
        });
      },
      child: Column(
        children: [
          Text(
            status,
            style: AppTypography.inter(
              fontSize: 14.0,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.accentBurgundy : AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 4.0),
          Container(
            height: 2.0,
            width: 40.0,
            color: isActive ? AppColors.accentBurgundy : Colors.transparent,
          ),
        ],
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

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: isSigned
                      ? AppColors.successGreen.withOpacity(0.1)
                      : isPending
                      ? AppColors.highlightOrange.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Text(
                  request.status,
                  style: AppTypography.inter(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                    color: isSigned
                        ? AppColors.successGreen
                        : isPending
                        ? AppColors.highlightOrange
                        : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          const Divider(color: AppColors.dividerGrey, height: 1.0),
          const SizedBox(height: 12.0),
          _buildMetaRow('Type', request.type),
          _buildMetaRow('Initiated By', request.initiatorName),
          _buildMetaRow(
            isSigned ? 'Date Signed' : 'Date Created',
            isSigned ? request.dateSigned : request.createdDate,
          ),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {
                  ref.read(appStateProvider.notifier).setActiveRequest(request);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          InvitationDetailsScreen(request: request),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.accentBurgundy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10.0,
                  ),
                ),
                child: Text(
                  'View Petition',
                  style: AppTypography.inter(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBurgundy,
                  ),
                ),
              ),
              if (isPending) ...[
                const SizedBox(width: 8.0),
                ElevatedButton(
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
                    backgroundColor: AppColors.accentBurgundy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 10.0,
                    ),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Sign Document',
                    style: AppTypography.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                ),
              ] else if (isSigned) ...[
                const SizedBox(width: 8.0),
                ElevatedButton(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 10.0,
                    ),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Download Copy',
                    style: AppTypography.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
          Text(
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
