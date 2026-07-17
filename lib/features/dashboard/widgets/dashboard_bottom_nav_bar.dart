import 'package:flutter/material.dart';
import '../../../core/constants/typography.dart';

class DashboardBottomNavigationBar extends StatelessWidget {
  final int currentTabIndex;
  final int pendingCount;
  final ValueChanged<int> onTabSelected;

  const DashboardBottomNavigationBar({
    Key? key,
    required this.currentTabIndex,
    required this.pendingCount,
    required this.onTabSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
    final isActive = currentTabIndex == index;

    return GestureDetector(
      onTap: () => onTabSelected(index),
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
}
