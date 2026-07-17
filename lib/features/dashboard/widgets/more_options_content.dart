import 'package:flutter/material.dart';
import '../../../core/constants/typography.dart';

class MoreOptionsContent extends StatelessWidget {
  final VoidCallback onClose;

  const MoreOptionsContent({
    Key? key,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            onTap: onClose,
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
            onTap: onClose,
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
