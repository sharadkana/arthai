import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/arthai_theme.dart';
import 'depth_3d.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: isDark ? ArthAIColors.navyMid : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.74,
          maxChildSize: 0.92,
          minChildSize: 0.42,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade500,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      Icon(Icons.grid_view_rounded,
                          color: ArthAIColors.goldBright, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'All ArthAI Modules',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: allWebNavItems.map((item) {
                      final active = widget.currentRoute == item.route;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        selected: active,
                        selectedTileColor:
                            ArthAIColors.gold.withValues(alpha: 0.12),
                        leading: Icon(
                          item.icon,
                          color: active
                              ? ArthAIColors.goldBright
                              : ArthAIColors.electricCyan,
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(item.section,
                            style: const TextStyle(fontSize: 11)),
                        trailing: const Icon(Icons.chevron_right_rounded,
                            size: 18),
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
      final selectedIdx = _mobileIndex(widget.currentRoute);
      return Scaffold(
        body: ArthAIBackdrop(
          child: SafeArea(bottom: false, child: widget.child),
        ),
        bottomNavigationBar: _MobileGlassNavBar(
          selectedIndex: selectedIdx,
          onTap: (i) => _onMobileTap(context, i),
        ),
      );
    }

    // Desktop / Web Glass Sidebar Layout
    final sidebarWidth = _sidebarCollapsed ? 76.0 : 250.0;
    final borderColor =
        isDark ? ArthAIColors.cardBorderDark : ArthAIColors.cardBorderLight;

    return Scaffold(
      body: ArthAIBackdrop(
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: sidebarWidth,
              decoration: BoxDecoration(
                color: isDark
                    ? ArthAIColors.navyMid.withValues(alpha: 0.92)
                    : Colors.white.withValues(alpha: 0.95),
                border: Border(right: BorderSide(color: borderColor)),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 64,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: ArthAIColors.goldPillGradient,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      ArthAIColors.gold.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.trending_up_rounded,
                                color: ArthAIColors.deepNavy, size: 21),
                          ),
                          if (!_sidebarCollapsed) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: RichText(
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? Colors.white
                                        : ArthAIColors.deepNavy,
                                  ),
                                  children: const [
                                    TextSpan(text: 'Arth'),
                                    TextSpan(
                                      text: 'AI',
                                      style: TextStyle(
                                          color: ArthAIColors.goldBright),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          IconButton(
                            tooltip: _sidebarCollapsed
                                ? 'Expand sidebar'
                                : 'Collapse sidebar',
                            icon: Icon(
                                _sidebarCollapsed
                                    ? Icons.chevron_right_rounded
                                    : Icons.chevron_left_rounded,
                                size: 20),
                            onPressed: () => setState(
                                () => _sidebarCollapsed = !_sidebarCollapsed),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(color: borderColor, height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 8),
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
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ArthAIColors.navyMid.withValues(alpha: 0.85)
                          : Colors.white.withValues(alpha: 0.90),
                      border: Border(bottom: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _titleForRoute(widget.currentRoute),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/import'),
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: const Text('Import'),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: ArthAIColors.emeraldGrowth,
                            foregroundColor: ArthAIColors.deepNavy,
                          ),
                          onPressed: () => context.push('/transactions/add'),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Entry'),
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
                letterSpacing: 0.9,
                color: isDark
                    ? ArthAIColors.textSecondaryDark
                    : ArthAIColors.textSecondaryLight,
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
            borderRadius: BorderRadius.circular(10),
            onTap: () => context.go(item.route),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: active
                    ? ArthAIColors.gold.withValues(alpha: isDark ? 0.16 : 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: active
                    ? Border.all(
                        color: ArthAIColors.gold.withValues(alpha: 0.45))
                    : null,
              ),
              child: Row(
                mainAxisAlignment: _sidebarCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    item.icon,
                    size: 19,
                    color: active
                        ? (isDark
                            ? ArthAIColors.goldBright
                            : ArthAIColors.deepNavy)
                        : (isDark
                            ? ArthAIColors.textSecondaryDark
                            : ArthAIColors.textSecondaryLight),
                  ),
                  if (!_sidebarCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? (isDark
                                  ? ArthAIColors.goldBright
                                  : ArthAIColors.deepNavy)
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

class _MobileGlassNavBar extends StatelessWidget {
  const _MobileGlassNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: isDark
              ? ArthAIColors.navyMid.withValues(alpha: 0.96)
              : Colors.white.withValues(alpha: 0.97),
          border: Border(
            top: BorderSide(
              color: isDark
                  ? ArthAIColors.cardBorderDark
                  : ArthAIColors.cardBorderLight,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            _NavTabItem(
              index: 0,
              selectedIndex: selectedIndex,
              icon: Icons.home_rounded,
              label: 'Home',
              onTap: onTap,
            ),
            _NavTabItem(
              index: 1,
              selectedIndex: selectedIndex,
              icon: Icons.receipt_long_rounded,
              label: 'Transactions',
              onTap: onTap,
            ),
            _NavTabItem(
              index: 2,
              selectedIndex: selectedIndex,
              icon: Icons.psychology_rounded,
              label: 'AI CFO',
              badge: 'AI',
              onTap: onTap,
            ),
            _NavTabItem(
              index: 3,
              selectedIndex: selectedIndex,
              icon: Icons.trending_up_rounded,
              label: 'Investments',
              onTap: onTap,
            ),
            _NavTabItem(
              index: 4,
              selectedIndex: selectedIndex,
              icon: Icons.grid_view_rounded,
              label: 'More',
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.index,
    required this.selectedIndex,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final int index;
  final int selectedIndex;
  final IconData icon;
  final String label;
  final ValueChanged<int> onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final active = index == selectedIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        isDark ? ArthAIColors.goldBright : ArthAIColors.electricBlue;
    final inactiveColor =
        isDark ? ArthAIColors.textSecondaryDark : ArthAIColors.textSecondaryLight;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
          decoration: active
              ? BoxDecoration(
                  color: activeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: activeColor.withValues(alpha: 0.45), width: 1),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon,
                      size: 21, color: active ? activeColor : inactiveColor),
                  if (badge != null)
                    Positioned(
                      right: -12,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: ArthAIColors.violet,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? activeColor : inactiveColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
