import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/typography.dart';
import '../../../state/app_state.dart';

class StatusFilters extends ConsumerWidget {
  final String activeTab;
  final String statusFilter;
  final ValueChanged<String> onStatusFilterChanged;

  const StatusFilters({
    Key? key,
    required this.activeTab,
    required this.statusFilter,
    required this.onStatusFilterChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (activeTab != 'All') return const SizedBox.shrink();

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
    final isActive = statusFilter == value;
    return GestureDetector(
      onTap: () => onStatusFilterChanged(value),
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
}
