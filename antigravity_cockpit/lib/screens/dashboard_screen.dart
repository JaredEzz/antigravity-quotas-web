import 'package:antigravity_cockpit/providers/dashboard_provider.dart';
import 'package:antigravity_cockpit/theme.dart';
import 'package:antigravity_cockpit/widgets/group_card.dart';
import 'package:antigravity_cockpit/widgets/profile_panel.dart';
import 'package:antigravity_cockpit/widgets/quota_card.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.snapshot == null && !provider.isLoading && provider.error == null) {
            return const LoginScreen();
          }

          if (provider.isLoading && provider.snapshot == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.snapshot == null) {
            return ErrorScreen(error: provider.error!);
          }

          // Show Dashboard
          final snapshot = provider.snapshot!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.rocket_launch, size: 28, color: AppTheme.textPrimary),
                            Gap(10),
                            Text(
                              'ANTIGRAVITY COCKPIT',
                              style: TextStyle(
                                fontSize: 24,
                                letterSpacing: 1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            if (provider.mockMode)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.orange),
                                ),
                                child: const Text('MOCK MODE', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            const Gap(10),
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: provider.refresh,
                              tooltip: 'Refresh',
                            ),
                            IconButton(
                              icon: const Icon(Icons.logout),
                              onPressed: provider.signOut,
                              tooltip: 'Sign Out',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(color: AppTheme.accent, thickness: 2),
                    const Gap(20),

                    // Status Bar
                    if (provider.mockMode)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                        ),
                        child: const Text(
                          'Warning: Running in Mock Mode. Data is simulated.',
                          style: TextStyle(color: AppTheme.warning),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    // Profile
                    if (snapshot.userInfo != null)
                      ProfilePanel(userInfo: snapshot.userInfo!),

                    const Gap(20),

                    // Grid
                    Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: [
                        // Groups
                        if (snapshot.groups != null)
                          ...snapshot.groups!.map((group) => SizedBox(
                            width: 300,
                            child: GroupCard(group: group),
                          )),

                        // Ungrouped Models (if needed, currently simplified logic assumes either grouped or not, but we can mix)
                        // For exact replica of extension logic:
                        // If model is in a group, it shows in group card.
                        // If logic produces groups, we show groups.
                        // If no groups, we show individual cards.

                        if (snapshot.groups == null || snapshot.groups!.isEmpty)
                          ...snapshot.models.map((model) => SizedBox(
                            width: 300,
                            child: QuotaCard(model: model),
                          )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.rocket_launch, size: 80, color: AppTheme.accent),
          const Gap(20),
          const Text(
            'Antigravity Cockpit',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const Gap(40),
          ElevatedButton.icon(
            icon: const Icon(Icons.login),
            label: const Text('Sign in with Google'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            onPressed: () {
              context.read<DashboardProvider>().signIn();
            },
          ),
          const Gap(20),
          TextButton(
            onPressed: () {
               context.read<DashboardProvider>().toggleMockMode();
            },
            child: const Text('Try Mock Mode (No Auth Required)', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          const Gap(40),
           const Padding(
             padding: EdgeInsets.symmetric(horizontal: 40.0),
             child: Text(
              'Note: To use real data, you must configure a valid Google Cloud Client ID in lib/services/api_service.dart and enable the Cloud Code API.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                       ),
           ),
        ],
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String error;

  const ErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          border: Border.all(color: AppTheme.danger),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppTheme.danger),
            const Gap(20),
            Text(
              'Connection Error',
              style: TextStyle(color: AppTheme.danger, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Gap(10),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const Gap(20),
            ElevatedButton(
              onPressed: () => context.read<DashboardProvider>().refresh(),
              child: const Text('Retry'),
            ),
             const Gap(10),
            TextButton(
               onPressed: () => context.read<DashboardProvider>().toggleMockMode(),
              child: const Text('Switch to Mock Mode'),
            )
          ],
        ),
      ),
    );
  }
}
