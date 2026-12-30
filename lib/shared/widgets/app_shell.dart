import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/arthai_theme.dart';

class NavItem {
  const NavItem({
    required this.label,
    required this.route,
    required this.icon,
    this.section = 'Overview',
  });

  final String label;
  final String route;
  final IconData icon;
  final String section;
}

const List<NavItem> allWebNavItems = [
  NavItem(label: 'Dashboard', route: '/', icon: Icons.space_dashboard_rounded, section: 'Overview'),
  NavItem(label: 'Transactions', route: '/transactions', icon: Icons.receipt_long_rounded, section: 'Money & Ledger'),
  NavItem(label: 'Accounts', route: '/accounts', icon: Icons.account_balance_rounded, section: 'Money & Ledger'),
  NavItem(label: 'Credit Cards', route: '/cards', icon: Icons.credit_card_rounded, section: 'Money & Ledger'),
  NavItem(label: 'Import Centre', route: '/import', icon: Icons.upload_file_rounded, section: 'Money & Ledger'),
  NavItem(label: 'Reconciliation', route: '/reconciliation', icon: Icons.fact_check_rounded, section: 'Money & Ledger'),
  NavItem(label: 'Budgets', route: '/budgets', icon: Icons.pie_chart_rounded, section: 'Planning & Debt'),
  NavItem(label: 'Recurring', route: '/recurring', icon: Icons.autorenew_rounded, section: 'Planning & Debt'),
  NavItem(label: 'Liabilities', route: '/liabilities', icon: Icons.trending_down_rounded, section: 'Planning & Debt'),
  NavItem(label: 'Assets', route: '/assets', icon: Icons.account_balance_wallet_rounded, section: 'Wealth'),
  NavItem(label: 'Investments', route: '/investments', icon: Icons.show_chart_rounded, section: 'Wealth'),
  NavItem(label: 'Goals', route: '/goals', icon: Icons.flag_rounded, section: 'Wealth'),
  NavItem(label: 'AI CFO', route: '/ai-cfo', icon: Icons.psychology_rounded, section: 'Intelligence'),
  NavItem(label: 'Recommendations', route: '/ai-cfo/recommendations', icon: Icons.lightbulb_rounded, section: 'Intelligence'),
  NavItem(label: 'Invest Intelligence', route: '/investments/intelligence', icon: Icons.verified_rounded, section: 'Intelligence'),
  NavItem(label: 'Wealth Projection', route: '/investments/projection', icon: Icons.timeline_rounded, section: 'Intelligence'),
  NavItem(label: 'Monthly Reports', route: '/reports/monthly', icon: Icons.assessment_rounded, section: 'Reports'),
  NavItem(label: 'Quarterly Reports', route: '/reports/quarterly', icon: Icons.calendar_view_month_rounded, section: 'Reports'),
  NavItem(label: 'Annual Reports', route: '/reports/annual', icon: Icons.summarize_rounded, section: 'Reports'),
  NavItem(label: 'Notifications', route: '/notifications', icon: Icons.notifications_rounded, section: 'System'),
  NavItem(label: 'Settings', route: '/settings', icon: Icons.settings_rounded, section: 'System'),
  NavItem(label: 'Privacy & Security', route: '/settings/privacy', icon: Icons.shield_rounded, section: 'System'),
  NavItem(label: 'Data Export', route: '/settings/export', icon: Icons.download_rounded, section: 'System'),
];

class ArthAIShell extends StatefulWidget {
  const ArthAIShell({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  final Widget child;
  final String currentRoute;

  @override
  State<ArthAIShell> createState() => _ArthAIShellState();
}

class _ArthAIShellState extends State<ArthAIShell> {
  bool _sidebarCollapsed = false;

  int _mobileIndex(String route) {
    if (route == '/') return 0;
    if (route.startsWith('/transactions')) return 1;
    if (route.startsWith('/ai-cfo')) return 2;
    if (route.startsWith('/investments')) return 3;
    return 4;
  }

  void _onMobileTap(BuildContext context, int idx) {
    switch (idx) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/transactions');
        break;
      case 2:
        context.go('/ai-cfo');
        break;
      case 3:
        context.go('/investments');
        break;
      case 4:
        _showMoreSheet(context);
        break;
    }
  }

  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        'All ArthAI Modules',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: allWebNavItems.map((item) {
                      final active = widget.currentRoute == item.route;
                      return ListTile(
                        leading: Icon(
                          item.icon,
                          color: active ? ArthAIColors.tealAccent : null,
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(item.section, style: const TextStyle(fontSize: 11)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          context.go(item.route);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isDesktop) {
      return Scaffold(
        body: SafeArea(child: widget.child),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/transactions/add'),
          backgroundColor: ArthAIColors.tealAccent,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add'),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _mobileIndex(widget.currentRoute),
          onDestinationSelected: (i) => _onMobileTap(context, i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Transactions'),
            NavigationDestination(icon: Icon(Icons.psychology_outlined), selectedIcon: Icon(Icons.psychology_rounded), label: 'AI CFO'),
            NavigationDestination(icon: Icon(Icons.show_chart_outlined), selectedIcon: Icon(Icons.show_chart_rounded), label: 'Investments'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'More'),
          ],
        ),
      );
    }

    // Desktop / Web Sidebar Layout
    final sidebarWidth = _sidebarCollapsed ? 74.0 : 244.0;
    final borderColor = isDark ? ArthAIColors.cardBorderDark : ArthAIColors.cardBorderLight;

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: sidebarWidth,
            decoration: BoxDecoration(
              color: isDark ? ArthAIColors.charcoal : Colors.white,
              border: Border(right: BorderSide(color: borderColor)),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 60,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: ArthAIColors.deepNavy,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(Icons.account_balance_wallet_rounded, color: ArthAIColors.tealBright, size: 19),
                        ),
                        if (!_sidebarCollapsed) ...[
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'ArthAI',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        IconButton(
                          tooltip: _sidebarCollapsed ? 'Expand sidebar' : 'Collapse sidebar',
                          icon: Icon(_sidebarCollapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: 20),
                          onPressed: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(color: borderColor, height: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    children: _buildSidebarItems(context, isDark),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isDark ? ArthAIColors.charcoal : Colors.white,
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _titleForRoute(widget.currentRoute),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/import'),
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: const Text('Import'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () => context.push('/transactions/add'),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Transaction'),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => context.go('/notifications'),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () => context.go('/settings'),
                        icon: const Icon(Icons.settings_outlined),
                      ),
                    ],
                  ),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSidebarItems(BuildContext context, bool isDark) {
    final List<Widget> widgets = [];
    String? lastSection;

    for (final item in allWebNavItems) {
      if (item.section != lastSection && !_sidebarCollapsed) {
        lastSection = item.section;
        widgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
            child: Text(
              item.section.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: isDark ? ArthAIColors.textSecondaryDark : ArthAIColors.textSecondaryLight,
              ),
            ),
          ),
        );
      }

      final active = widget.currentRoute == item.route;
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 1.5),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: () => context.go(item.route),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: _sidebarCollapsed ? 12 : 12,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: active
                    ? ArthAIColors.tealAccent.withValues(alpha: isDark ? 0.20 : 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: _sidebarCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Icon(
                    item.icon,
                    size: 19,
                    color: active
                        ? (isDark ? ArthAIColors.tealBright : ArthAIColors.tealAccent)
                        : (isDark ? ArthAIColors.textSecondaryDark : ArthAIColors.textSecondaryLight),
                  ),
                  if (!_sidebarCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                          color: active
                              ? (isDark ? ArthAIColors.tealBright : ArthAIColors.deepNavy)
                              : null,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  String _titleForRoute(String route) {
    for (final item in allWebNavItems) {
      if (item.route == route) return item.label;
    }
    if (route.startsWith('/transactions/')) return 'Transaction Details';
    if (route.startsWith('/investments/')) return 'Investment Details';
    return 'ArthAI';
  }
}
