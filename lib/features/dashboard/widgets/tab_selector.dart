import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/typography.dart';

class TabSelector extends StatelessWidget {
  final String activeTab;
  final int draftCount;
  final int pendingCount;
  final ValueChanged<String> onTabChanged;

  const TabSelector({
    Key? key,
    required this.activeTab,
    required this.draftCount,
    required this.pendingCount,
    required this.onTabChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
    final isActive = activeTab == value;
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
        onTap: () => onTabChanged(value),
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
}
