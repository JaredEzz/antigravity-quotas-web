import 'package:antigravity_cockpit/models.dart';
import 'package:antigravity_cockpit/theme.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class QuotaCard extends StatelessWidget {
  final ModelQuotaInfo model;

  const QuotaCard({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final percent = (model.remainingFraction ?? 0.0).clamp(0.0, 1.0);
    final color = percent > 0.3
        ? AppTheme.accent
        : percent > 0.1
            ? AppTheme.warning
            : AppTheme.danger;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    model.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Progress Circle
            CircularPercentIndicator(
              radius: 60.0,
              lineWidth: 10.0,
              percent: percent,
              center: Text(
                '${(percent * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              progressColor: color,
              backgroundColor: AppTheme.borderColor,
              circularStrokeCap: CircularStrokeCap.round,
              animation: true,
            ),

            const SizedBox(height: 15),

            // Info Rows
            _buildInfoRow('Resets in', model.timeUntilResetFormatted),
            const SizedBox(height: 6),
            _buildInfoRow('At', model.resetTimeDisplay, isSmall: true),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isSmall = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: isSmall ? 11 : 13,
          ),
        ),
      ],
    );
  }
}
