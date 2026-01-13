import 'package:antigravity_cockpit/models.dart';
import 'package:antigravity_cockpit/theme.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ProfilePanel extends StatefulWidget {
  final UserInfo userInfo;

  const ProfilePanel({super.key, required this.userInfo});

  @override
  State<ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends State<ProfilePanel> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _isExpanded = !_isExpanded),
            icon: Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 16,
              color: AppTheme.textSecondary,
            ),
            label: Text(
              _isExpanded ? 'Hide Profile' : 'Show Profile',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ),
        if (_isExpanded)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Column(
              children: [
                _buildRow('User', widget.userInfo.name),
                _buildRow('Email', widget.userInfo.email),
                _buildRow('Tier', widget.userInfo.tierDescription, isBadge: true),
                const Divider(color: AppTheme.borderColor),
                _buildRow('Prompt Credits', '${widget.userInfo.availablePromptCredits} / ${widget.userInfo.monthlyPromptCredits}'),
                _buildRow('Flow Credits', '${widget.userInfo.availableFlowCredits} / ${widget.userInfo.monthlyFlowCredits}'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRow(String label, String value, {bool isBadge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          isBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ],
      ),
    );
  }
}
