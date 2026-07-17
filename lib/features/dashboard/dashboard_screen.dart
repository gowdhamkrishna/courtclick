import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'widgets/dashboard_bottom_nav_bar.dart';
import 'widgets/dashboard_empty_state.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/document_request_list.dart';
import 'widgets/more_options_content.dart';
import 'widgets/status_filters.dart';
import 'widgets/tab_selector.dart';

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
          DashboardHeader(
            onMenuPressed: () {
              setState(() {
                _currentTabIndex = 4;
              });
            },
          ),
          TabSelector(
            activeTab: _activeTab,
            draftCount: state.allRequests
                .where((r) => r.status == 'Draft')
                .length,
            pendingCount: pendingCount,
            onTabChanged: (tab) {
              setState(() {
                _activeTab = tab;
              });
            },
          ),
          StatusFilters(
            activeTab: _activeTab,
            statusFilter: _statusFilter,
            onStatusFilterChanged: (filter) {
              setState(() {
                _statusFilter = filter;
              });
            },
          ),
          Expanded(
            child: filteredRequests.isEmpty
                ? const DashboardEmptyState()
                : DocumentRequestList(requests: filteredRequests),
          ),
        ],
      );
    } else if (_currentTabIndex == 4) {
      bodyContent = MoreOptionsContent(
        onClose: () {
          setState(() {
            _currentTabIndex = 2;
          });
        },
      );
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
      bottomNavigationBar: DashboardBottomNavigationBar(
        currentTabIndex: _currentTabIndex,
        pendingCount: pendingCount,
        onTabSelected: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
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
}
