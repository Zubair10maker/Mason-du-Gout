import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models.dart';
import '../../state/auth_provider.dart';
import '../../state/store_providers.dart';
import '../cart/cart_screens.dart';
import 'admin_panels.dart';

enum AdminSection {
  overview,
  menu,
  orders,
  reservations,
  promotions,
  customers,
  messages,
  analytics,
}

extension AdminSectionX on AdminSection {
  String get label {
    switch (this) {
      case AdminSection.overview:
        return 'Overview';
      case AdminSection.menu:
        return 'Menu Management';
      case AdminSection.orders:
        return 'Orders';
      case AdminSection.reservations:
        return 'Reservations';
      case AdminSection.promotions:
        return 'Promotions';
      case AdminSection.customers:
        return 'Customers';
      case AdminSection.messages:
        return 'Messages';
      case AdminSection.analytics:
        return 'Analytics';
    }
  }

  IconData get icon {
    switch (this) {
      case AdminSection.overview:
        return Icons.dashboard_outlined;
      case AdminSection.menu:
        return Icons.restaurant_menu_rounded;
      case AdminSection.orders:
        return Icons.receipt_long_outlined;
      case AdminSection.reservations:
        return Icons.event_available_outlined;
      case AdminSection.promotions:
        return Icons.local_offer_outlined;
      case AdminSection.customers:
        return Icons.people_outline_rounded;
      case AdminSection.messages:
        return Icons.mark_email_unread_outlined;
      case AdminSection.analytics:
        return Icons.insights_outlined;
    }
  }
}

class AdminShellScreen extends StatefulWidget {
  final AdminSection initialSection;
  const AdminShellScreen({super.key, this.initialSection = AdminSection.overview});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late AdminSection _section = widget.initialSection;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = context.watch<AuthProvider>();
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1020;

    // Access control
    if (!auth.isLoggedIn) {
      return Scaffold(
        backgroundColor: BrandColors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(onDark: true, fontSize: 22),
                const SizedBox(height: 30),
                Text(
                  context.tr('Admin access required'),
                  style: AppType.serif(size: 32, color: BrandColors.cream),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('Sign in as administrator to manage the restaurant.'),
                  textAlign: TextAlign.center,
                  style: AppType.sans(size: 13.5, color: BrandColors.cream.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton(
                      label: context.tr('Sign In'),
                      icon: Icons.login_rounded,
                      onPressed: () => context.go('/login?next=/admin'),
                    ),
                    AppButton(
                      label: context.tr('Back to Home'),
                      variant: AppButtonVariant.outlineLight,
                      onPressed: () => context.go('/'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!auth.isAdmin) {
      return Scaffold(
        backgroundColor: BrandColors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 46, color: Color(0xFFC6A15B)),
                const SizedBox(height: 16),
                Text(
                  context.tr('Admin access required'),
                  style: AppType.serif(size: 32, color: BrandColors.cream),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('This account does not have administrator permissions.'),
                  textAlign: TextAlign.center,
                  style: AppType.sans(size: 13.5, color: BrandColors.cream.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton(
                      label: context.tr('My Account'),
                      onPressed: () => context.go('/account'),
                    ),
                    AppButton(
                      label: context.tr('Sign Out'),
                      variant: AppButtonVariant.outlineLight,
                      onPressed: () => auth.signOut(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget content = _buildSection();

    if (isDesktop) {
      return Scaffold(
        backgroundColor: p.background,
        body: Row(
          children: [
            _AdminSidebar(
              section: _section,
              onSelect: (s) => setState(() => _section = s),
            ),
            Expanded(
              child: Column(
                children: [
                  _AdminTopBar(section: _section),
                  Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: content)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      drawer: Drawer(
        backgroundColor: BrandColors.black,
        child: _AdminSidebar(
          section: _section,
          onSelect: (s) {
            Navigator.of(context).pop();
            setState(() => _section = s);
          },
          inDrawer: true,
        ),
      ),
      appBar: AppBar(
        backgroundColor: BrandColors.black,
        foregroundColor: BrandColors.cream,
        title: Text(
          context.tr(_section.label),
          style: AppType.serif(size: 20, color: BrandColors.cream),
        ),
        actions: [
          IconButton(
            tooltip: context.tr('View Site'),
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.open_in_new_rounded, size: 19, color: BrandColors.cream),
          ),
        ],
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(18), child: content),
    );
  }

  Widget _buildSection() {
    switch (_section) {
      case AdminSection.overview:
        return const AdminOverview();
      case AdminSection.menu:
        return const AdminMenuPanel();
      case AdminSection.orders:
        return const AdminOrdersPanel();
      case AdminSection.reservations:
        return const AdminReservationsPanel();
      case AdminSection.promotions:
        return const AdminPromotionsPanel();
      case AdminSection.customers:
        return const AdminCustomersPanel();
      case AdminSection.messages:
        return const AdminMessagesPanel();
      case AdminSection.analytics:
        return const AdminAnalytics();
    }
  }
}

class _AdminSidebar extends StatelessWidget {
  final AdminSection section;
  final ValueChanged<AdminSection> onSelect;
  final bool inDrawer;

  const _AdminSidebar({required this.section, required this.onSelect, this.inDrawer = false});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final auth = context.watch<AuthProvider>();
    final pt = context.palette;
    const gold = Color(0xFFC6A15B);

    return Container(
      width: 254,
      color: BrandColors.black,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandLogo(onDark: true, fontSize: 18),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('Admin Dashboard').toUpperCase(),
                    style: AppType.overline(size: 9, color: gold.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0x22C6A15B)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                children: [
                  for (final s in AdminSection.values)
                    _SidebarItem(
                      icon: s.icon,
                      label: context.tr(s.label),
                      selected: s == section,
                      badge: s == AdminSection.messages && admin.unreadMessages > 0 ? '${admin.unreadMessages}' : null,
                      onTap: () => onSelect(s),
                    ),
                ],
              ),
            ),
            const Divider(color: Color(0x22C6A15B)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: gold.withValues(alpha: 0.2),
                        child: Text(
                          auth.user!.name.isNotEmpty ? auth.user!.name[0] : 'A',
                          style: AppType.serif(size: 15, color: gold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.user!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: pt.cream),
                            ),
                            Text(
                              auth.user!.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.sans(size: 10.5, color: pt.cream.withValues(alpha: 0.5)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SidebarAction(
                          icon: Icons.public_rounded,
                          label: context.tr('View Site'),
                          onTap: () => context.go('/'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SidebarAction(
                          icon: Icons.logout_rounded,
                          label: context.tr('Sign Out'),
                          onTap: () async {
                            await auth.signOut();
                            if (context.mounted) context.go('/');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const gold = Color(0xFFC6A15B);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? gold.withValues(alpha: 0.14) : Colors.transparent,
            border: Border(
              left: BorderSide(color: selected ? gold : Colors.transparent, width: 2),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: selected ? gold : p.cream.withValues(alpha: 0.65)),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  style: AppType.sans(
                    size: 12.5,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? gold : p.cream.withValues(alpha: 0.8),
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    badge!,
                    style: AppType.sans(size: 10, weight: FontWeight.w700, color: BrandColors.black),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SidebarAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0x44C6A15B)),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: const Color(0xFFC6A15B)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.sans(size: 10.5, weight: FontWeight.w500, color: const Color(0xFFF8F4EC)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  final AdminSection section;
  const _AdminTopBar({required this.section});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Admin Dashboard').toUpperCase(),
                  style: AppType.overline(size: 9, color: p.gold),
                ),
                const SizedBox(height: 4),
                Text(context.tr(section.label), style: AppType.serif(size: 26, color: p.textPrimary)),
              ],
            ),
          ),
          Text(formatDateShort(DateTime.now()), style: AppType.sans(size: 12, color: p.textMuted)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Analytics helpers
// ---------------------------------------------------------------------------

class AnalyticsData {
  final List<double> last7Revenue;
  final List<String> last7Labels;
  final Map<MenuCategory, double> categoryRevenue;
  final Map<String, int> statusCounts;
  final List<({MenuItem item, int qty, double revenue})> topItems;

  const AnalyticsData({
    required this.last7Revenue,
    required this.last7Labels,
    required this.categoryRevenue,
    required this.statusCounts,
    required this.topItems,
  });

  static AnalyticsData from(List<Order> orders, List<MenuItem> menu) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final revenue = List<double>.filled(7, 0);
    final labels = <String>[];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    for (var i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      labels.add(weekdays[d.weekday - 1]);
      for (final o in orders) {
        if (o.status == 'cancelled') continue;
        final od = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day);
        if (od == d) revenue[6 - i] += o.total;
      }
    }

    final itemMap = {for (final m in menu) m.id: m};
    final catRev = <MenuCategory, double>{};
    final qtyByItem = <String, int>{};
    final revByItem = <String, double>{};
    final status = <String, int>{};

    for (final o in orders) {
      status[o.status] = (status[o.status] ?? 0) + 1;
      if (o.status == 'cancelled') continue;
      for (final line in o.items) {
        final item = itemMap[line.itemId];
        final cat = item?.category ?? MenuCategory.mains;
        catRev[cat] = (catRev[cat] ?? 0) + line.lineTotal;
        qtyByItem[line.itemId] = (qtyByItem[line.itemId] ?? 0) + line.quantity;
        revByItem[line.itemId] = (revByItem[line.itemId] ?? 0) + line.lineTotal;
      }
    }

    final top = qtyByItem.entries
        .where((e) => itemMap.containsKey(e.key))
        .map((e) => (item: itemMap[e.key]!, qty: e.value, revenue: revByItem[e.key] ?? 0))
        .toList()
      ..sort((a, b) => b.qty.compareTo(a.qty));

    return AnalyticsData(
      last7Revenue: revenue,
      last7Labels: labels,
      categoryRevenue: catRev,
      statusCounts: status,
      topItems: top.take(6).toList(),
    );
  }

  double get totalRevenue => categoryRevenue.values.fold(0, (s, v) => s + v);
}

// ---------------------------------------------------------------------------
// Overview
// ---------------------------------------------------------------------------

class AdminOverview extends StatelessWidget {
  const AdminOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().all;
    final menu = context.watch<MenuProvider>().items;
    final reservations = context.watch<ReservationProvider>().all;
    final customers = context.watch<AuthProvider>().customers;
    final data = AnalyticsData.from(orders, menu);

    final validOrders = orders.where((o) => o.status != 'cancelled').toList();
    final totalRevenue = validOrders.fold<double>(0, (s, o) => s + o.total);
    final activeReservations = reservations.where((r) => r.status != 'cancelled').length;
    final width = MediaQuery.of(context).size.width;
    final twoCol = width >= 1000;

    final stats = [
      (context.tr('Total Orders'), '${orders.length}', Icons.receipt_long_outlined, '${validOrders.length} ${context.tr('completed')}'),
      (context.tr('Total Revenue'), formatEuro(totalRevenue), Icons.euro_rounded, '${context.tr('Avg. order')} ${formatEuro(validOrders.isEmpty ? 0 : totalRevenue / validOrders.length)}'),
      (context.tr('Total Reservations'), '$activeReservations', Icons.event_available_outlined, '${reservations.where((r) => r.status == 'pending').length} ${context.tr('pending')}'),
      (context.tr('Total Customers'), '${customers.length}', Icons.people_outline_rounded, '${orders.map((o) => o.email).toSet().length} ${context.tr('unique guests')}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 1080 ? 4 : (c.maxWidth >= 600 ? 2 : 1);
            const spacing = 16.0;
            final w = (c.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final s in stats)
                  SizedBox(
                    width: w,
                    child: _StatCard(title: s.$1, value: s.$2, icon: s.$3, hint: s.$4),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (twoCol)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _Card(title: context.tr('Revenue (last 7 days)'), child: BarChart(data: data))),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _Card(title: context.tr('Orders by Category'), child: CategoryDonut(data: data))),
            ],
          )
        else ...[
          _Card(title: context.tr('Revenue (last 7 days)'), child: BarChart(data: data)),
          const SizedBox(height: 16),
          _Card(title: context.tr('Orders by Category'), child: CategoryDonut(data: data)),
        ],
        const SizedBox(height: 24),
        if (twoCol)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _Card(title: context.tr('Recent Orders'), child: _RecentOrders(orders: orders.take(6).toList()))),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: _Card(
                  title: context.tr('Upcoming Reservations'),
                  child: _UpcomingReservations(reservations: reservations.where((r) => r.status != 'cancelled').take(5).toList()),
                ),
              ),
            ],
          )
        else ...[
          _Card(title: context.tr('Recent Orders'), child: _RecentOrders(orders: orders.take(6).toList())),
          const SizedBox(height: 16),
          _Card(
            title: context.tr('Upcoming Reservations'),
            child: _UpcomingReservations(reservations: reservations.where((r) => r.status != 'cancelled').take(5).toList()),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String hint;

  const _StatCard({required this.title, required this.value, required this.icon, required this.hint});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.6), shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: p.gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr(title),
                  style: AppType.sans(size: 12, weight: FontWeight.w500, color: p.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: AppType.serif(size: 30, weight: FontWeight.w700, color: p.textPrimary, height: 1.1)),
          const SizedBox(height: 6),
          Text(hint, style: AppType.sans(size: 11, color: p.textMuted)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr(title), style: AppType.serif(size: 21, color: p.textPrimary)),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  final List<Order> orders;
  const _RecentOrders({required this.orders});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (orders.isEmpty) {
      return StateView(icon: Icons.receipt_long_outlined, title: context.tr('No orders'), message: context.tr('New orders will appear here.'), compact: true);
    }
    return Column(
      children: [
        for (final o in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.6), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    o.customerName.isNotEmpty ? o.customerName[0].toUpperCase() : 'G',
                    style: AppType.serif(size: 16, color: p.gold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.customerName, style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.textPrimary)),
                      Text(
                        '${o.orderNumber} · ${formatDateShort(o.createdAt)}',
                        style: AppType.sans(size: 11, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatEuro(o.total), style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 3),
                    OrderStatusBadge(status: o.status),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _UpcomingReservations extends StatelessWidget {
  final List<Reservation> reservations;
  const _UpcomingReservations({required this.reservations});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (reservations.isEmpty) {
      return StateView(icon: Icons.event_available_outlined, title: context.tr('No reservations'), message: context.tr('New reservations will appear here.'), compact: true);
    }
    return Column(
      children: [
        for (final r in reservations)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.6), borderRadius: BorderRadius.circular(2)),
                  alignment: Alignment.center,
                  child: Icon(Icons.event_available_outlined, size: 18, color: p.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name, style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.textPrimary)),
                      Text(
                        '${formatDateKey(r.date)} · ${r.time} · ${r.guests} ${context.tr(r.guests == 1 ? 'guest' : 'guests')}',
                        style: AppType.sans(size: 11, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                TagBadge(
                  label: context.tr(r.status == 'confirmed' ? 'Confirmed' : 'Pending'),
                  color: r.status == 'confirmed' ? const Color(0xFF4E8A57) : const Color(0xFFA27B3C),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Charts
// ---------------------------------------------------------------------------

class BarChart extends StatelessWidget {
  final AnalyticsData data;
  final double height;
  const BarChart({super.key, required this.data, this.height = 190});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final values = data.last7Revenue;
    final maxValue = values.fold<double>(0, math.max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            values[i] <= 0 ? '' : '€${values[i].toStringAsFixed(0)}',
                            style: AppType.sans(size: 9.5, color: p.textMuted),
                          ),
                          const SizedBox(height: 4),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: values[i] / safeMax),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (context, t, _) => Container(
                              height: (height - 58) * t + (values[i] > 0 ? 4 : 2),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [p.gold, p.gold.withValues(alpha: 0.45)],
                                ),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: p.border),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final label in data.last7Labels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppType.sans(size: 10.5, color: p.textMuted),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class CategoryDonut extends StatelessWidget {
  final AnalyticsData data;
  const CategoryDonut({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final entries = MenuCategory.values
        .map((c) => (category: c, value: data.categoryRevenue[c] ?? 0.0))
        .where((e) => e.value > 0)
        .toList();
    final colors = [
      p.gold,
      const Color(0xFF8A6D3B),
      const Color(0xFF4E8A57),
      const Color(0xFF5B6E8C),
      const Color(0xFFB36C5B),
    ];
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    final french = context.isFrench;

    if (entries.isEmpty) {
      return StateView(icon: Icons.pie_chart_outline_rounded, title: context.tr('No data yet'), message: context.tr('Sales will appear here.'), compact: true);
    }

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: Row(
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: CustomPaint(
                  painter: _DonutPainter(
                    values: entries.map((e) => e.value).toList(),
                    colors: colors.take(entries.length).toList(),
                    baseColor: p.border,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatEuro(total).replaceAll('.00', ''),
                          style: AppType.serif(size: 19, weight: FontWeight.w700, color: p.textPrimary),
                        ),
                        Text(context.tr('Sales'), style: AppType.sans(size: 10, color: p.textMuted)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < entries.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          children: [
                            Container(width: 9, height: 9, color: colors[i]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                french ? entries[i].category.labelFr : entries[i].category.label,
                                style: AppType.sans(size: 11.5, color: p.textMuted),
                              ),
                            ),
                            Text(
                              '${(entries[i].value / total * 100).toStringAsFixed(0)}%',
                              style: AppType.sans(size: 11.5, weight: FontWeight.w600, color: p.textPrimary),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color baseColor;

  _DonutPainter({required this.values, required this.colors, required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.17;
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = baseColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);

    final total = values.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.baseColor != baseColor;
}

// ---------------------------------------------------------------------------
// Analytics
// ---------------------------------------------------------------------------

class AdminAnalytics extends StatelessWidget {
  const AdminAnalytics({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final orders = context.watch<OrderProvider>().all;
    final menu = context.watch<MenuProvider>().items;
    final data = AnalyticsData.from(orders, menu);
    final width = MediaQuery.of(context).size.width;
    final wide = width >= 1050;

    final valid = orders.where((o) => o.status != 'cancelled').toList();
    final avgOrder = valid.isEmpty ? 0.0 : valid.fold<double>(0, (s, o) => s + o.total) / valid.length;
    final maxQty = data.topItems.isEmpty ? 1 : data.topItems.first.qty;
    final french = context.isFrench;

    final stats = [
      (context.tr('Total Revenue'), formatEuro(valid.fold<double>(0, (s, o) => s + o.total)), Icons.euro_rounded, '${valid.length} ${context.tr('paid orders')}'),
      (context.tr('Avg. order'), formatEuro(avgOrder), Icons.trending_up_rounded, context.tr('Per completed order')),
      (context.tr('Cancelled'), '${orders.where((o) => o.status == 'cancelled').length}', Icons.cancel_outlined, context.tr('All time')),
      (context.tr('Menu Items'), '${menu.length}', Icons.restaurant_menu_rounded, '${menu.where((m) => m.isAvailable).length} ${context.tr('available')}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 1080 ? 4 : (c.maxWidth >= 600 ? 2 : 1);
            const spacing = 16.0;
            final w = (c.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final s in stats)
                  SizedBox(width: w, child: _StatCard(title: s.$1, value: s.$2, icon: s.$3, hint: s.$4)),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _Card(title: context.tr('Revenue (last 7 days)'), child: BarChart(data: data, height: 240))),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _Card(title: context.tr('Orders by Category'), child: CategoryDonut(data: data))),
            ],
          )
        else ...[
          _Card(title: context.tr('Revenue (last 7 days)'), child: BarChart(data: data, height: 240)),
          const SizedBox(height: 16),
          _Card(title: context.tr('Orders by Category'), child: CategoryDonut(data: data)),
        ],
        const SizedBox(height: 24),
        _Card(
          title: context.tr('Top Selling Dishes'),
          child: data.topItems.isEmpty
              ? StateView(icon: Icons.bar_chart_rounded, title: context.tr('No data yet'), message: context.tr('Sales will appear here.'), compact: true)
              : Column(
                  children: [
                    for (var i = 0; i < data.topItems.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 26,
                              child: Text(
                                '${i + 1}',
                                style: AppType.serif(size: 20, weight: FontWeight.w700, color: p.gold),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          data.topItems[i].item.displayName(french),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.textPrimary),
                                        ),
                                      ),
                                      Text(
                                        '${data.topItems[i].qty} ${context.tr('sold')} · ${formatEuro(data.topItems[i].revenue)}',
                                        style: AppType.sans(size: 11.5, color: p.textMuted),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(2),
                                    child: LinearProgressIndicator(
                                      value: data.topItems[i].qty / maxQty,
                                      minHeight: 5,
                                      backgroundColor: p.border,
                                      valueColor: AlwaysStoppedAnimation(p.gold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
        _Card(
          title: context.tr('Order Status Breakdown'),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final entry in data.statusCounts.entries)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: p.goldSoft.withValues(alpha: p.isDark ? 0.35 : 0.5), borderRadius: BorderRadius.circular(2)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr(Order.statusLabel(entry.key)),
                        style: AppType.sans(size: 12, color: p.textMuted),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${entry.value}',
                        style: AppType.serif(size: 18, weight: FontWeight.w700, color: p.textPrimary),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
