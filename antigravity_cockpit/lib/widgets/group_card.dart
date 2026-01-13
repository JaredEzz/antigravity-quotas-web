import 'package:antigravity_cockpit/models.dart';
import 'package:antigravity_cockpit/theme.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class GroupCard extends StatelessWidget {
  final QuotaGroup group;

  const GroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.accent),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.cardBg,
              AppTheme.accent.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.folder_open, color: AppTheme.accent, size: 20),
                const Gap(8),
                Text(
                  group.groupName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Gap(16),
            ...group.models.map((model) => _buildModelRow(model)),
            const Divider(color: AppTheme.borderColor),
            const Gap(8),
             Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resets in',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                Text(
                  group.timeUntilResetFormatted,
                   style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelRow(ModelQuotaInfo model) {
    final percent = (model.remainingFraction ?? 0.0).clamp(0.0, 1.0);
    final color = percent > 0.3
        ? AppTheme.accent
        : percent > 0.1
            ? AppTheme.warning
            : AppTheme.danger;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              model.label,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Gap(8),
          Text(
            '${(percent * 100).toInt()}%',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
