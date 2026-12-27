import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/seed.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/store_providers.dart';
import '../cart/cart_screens.dart';
import '../menu/dish_widgets.dart';
import '../reservations/reservations_screen.dart';
import '../shell/app_shell.dart';

String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required field' : null;

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: p.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageBanner(
              overline: context.tr('My Account'),
              title: user == null ? context.tr('Sign In') : user.name,
              subtitle: user == null
                  ? context.tr('Sign in to manage your reservations, orders and favourite dishes.')
                  : user.email,
              imageUrl: RestaurantInfo.heroImage,
              height: 300,
            ),
            if (user == null)
              StateView(
                icon: Icons.person_outline_rounded,
                title: context.tr('Sign in to view your profile'),
                message: context.tr('Manage your orders, reservations and favourite dishes in one place.'),
                actionLabel: context.tr('Sign In'),
                onAction: () => context.go('/login?next=/account'),
              )
            else
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 40, vertical: isMobile ? 32 : 52),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tabs
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final entry in [
                                (0, context.tr('Profile'), Icons.person_outline),
                                (1, context.tr('My Orders'), Icons.receipt_long_outlined),
                                (2, context.tr('Saved Favorites'), Icons.favorite_border_rounded),
                                (3, context.tr('Manage Reservations'), Icons.event_available_outlined),
                              ])
                                _TabButton(
                                  label: entry.$2,
                                  icon: entry.$3,
                                  selected: _tab == entry.$1,
                                  onTap: () => setState(() => _tab = entry.$1),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (_tab == 0) _ProfileTab(auth: auth),
                        if (_tab == 1) _OrdersTab(userId: user.id),
                        if (_tab == 2) _FavoritesTab(),
                        if (_tab == 3) _ReservationsTab(userId: user.id),
                      ],
                    ),
                  ),
                ),
              ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? BrandColors.black : Colors.transparent,
            border: Border.all(color: selected ? BrandColors.black : p.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? p.gold : p.textMuted),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppType.sans(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: selected ? p.gold : p.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile
// ---------------------------------------------------------------------------

class _ProfileTab extends StatefulWidget {
  final AuthProvider auth;
  const _ProfileTab({required this.auth});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _city;
  late final TextEditingController _postal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.auth.user!;
    _name = TextEditingController(text: u.name);
    _email = TextEditingController(text: u.email);
    _phone = TextEditingController(text: u.phone);
    _address = TextEditingController(text: u.address);
    _city = TextEditingController(text: u.city);
    _postal = TextEditingController(text: u.postalCode);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _postal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final error = await context.read<AuthProvider>().updateProfile(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          address: _address.text,
          city: _city.text,
          postalCode: _postal.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error == null) {
      showSnack(context, context.trRead('Profile updated.'));
    } else {
      showSnack(context, context.trRead(error));
    }
  }

  Future<void> _signOut() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = widget.auth;
    final user = auth.user!;
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 860;
        final form = Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('Personal Information'), style: AppType.serif(size: 24, color: p.textPrimary)),
              const SizedBox(height: 18),
              AppTextField(label: context.tr('Full Name'), controller: _name, icon: Icons.person_outline, validator: _req),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: context.tr('Email'),
                      controller: _email,
                      icon: Icons.mail_outline,
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                          return context.trRead('Please enter a valid email');
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: AppTextField(label: context.tr('Phone Number'), controller: _phone, icon: Icons.phone_outlined, validator: _req),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(context.tr('Saved Address'), style: AppType.serif(size: 24, color: p.textPrimary)),
              const SizedBox(height: 18),
              AppTextField(label: context.tr('Street Address'), controller: _address, icon: Icons.home_outlined),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: AppTextField(label: context.tr('City'), controller: _city)),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: AppTextField(label: context.tr('Postal Code'), controller: _postal)),
                ],
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  AppButton(
                    label: context.tr('Update Profile'),
                    icon: Icons.save_outlined,
                    loading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                  AppButton(
                    label: context.tr('Sign Out'),
                    variant: AppButtonVariant.outline,
                    icon: Icons.logout_rounded,
                    onPressed: _signOut,
                  ),
                ],
              ),
            ],
          ),
        );

        final side = Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: p.goldSoft,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'M',
                  style: AppType.serif(size: 26, color: p.gold),
                ),
              ),
              const SizedBox(height: 14),
              Text(user.name, style: AppType.serif(size: 24, color: p.textPrimary)),
              const SizedBox(height: 4),
              Text(user.email, style: AppType.sans(size: 12.5, color: p.textMuted)),
              const SizedBox(height: 6),
              TagBadge(
                label: context.tr(user.isAdmin ? 'Administrator' : 'Customer'),
                color: p.gold,
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 14),
              Text(
                '${context.tr('Member since')} ${formatDateShort(user.createdAt)}',
                style: AppType.sans(size: 12, color: p.textMuted),
              ),
              if (user.isAdmin) ...[
                const SizedBox(height: 18),
                AppButton(
                  label: context.tr('Admin Panel'),
                  icon: Icons.admin_panel_settings_outlined,
                  expand: true,
                  height: 46,
                  fontSize: 11,
                  onPressed: () => context.go('/admin'),
                ),
              ],
              const SizedBox(height: 18),
              AppButton(
                label: context.tr('Sign Out'),
                variant: AppButtonVariant.ghost,
                icon: Icons.logout_rounded,
                expand: true,
                height: 44,
                fontSize: 11,
                onPressed: _signOut,
              ),
            ],
          ),
        );

        return wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: form),
                  const SizedBox(width: 32),
                  Expanded(flex: 3, child: side),
                ],
              )
            : Column(children: [side, const SizedBox(height: 24), form]);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Orders
// ---------------------------------------------------------------------------

class _OrdersTab extends StatelessWidget {
  final String userId;
  const _OrdersTab({required this.userId});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final orders = context.watch<OrderProvider>().ordersFor(userId);
    if (orders.isEmpty) {
      return StateView(
        icon: Icons.receipt_long_outlined,
        title: context.tr('No orders yet'),
        message: context.tr('Your order history will appear here.'),
        actionLabel: context.tr('Explore Menu'),
        onAction: () => context.go('/menu'),
      );
    }
    return Column(
      children: [
        for (final o in orders)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.orderNumber, style: AppType.serif(size: 20, color: p.textPrimary)),
                          const SizedBox(height: 3),
                          Text(
                            '${formatDateTime(o.createdAt)} · ${context.tr(o.fulfillment == 'takeaway' ? 'Takeaway' : 'Delivery')}',
                            style: AppType.sans(size: 12, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    OrderStatusBadge(status: o.status),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  o.items.map((l) => '${l.quantity}× ${l.displayName(context.isFrench)}').join(' · '),
                  style: AppType.sans(size: 12.5, color: p.textMuted, height: 1.6),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(formatEuro(o.total), style: AppType.serif(size: 21, weight: FontWeight.w700, color: p.gold)),
                    const Spacer(),
                    AppButton(
                      label: context.tr('Track Order'),
                      variant: AppButtonVariant.outline,
                      height: 40,
                      fontSize: 10.5,
                      horizontalPadding: 16,
                      onPressed: () => context.go('/track/${o.id}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Favorites
// ---------------------------------------------------------------------------

class _FavoritesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final menu = context.watch<MenuProvider>();
    final items = menu.items.where((m) => fav.isFavorite(m.id)).toList();
    if (items.isEmpty) {
      return StateView(
        icon: Icons.favorite_border_rounded,
        title: context.tr('No favorites yet'),
        message: context.tr('Tap the heart on any dish to save it here.'),
        actionLabel: context.tr('Explore Menu'),
        onAction: () => context.go('/menu'),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
        const spacing = 20.0;
        final w = (c.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              DishCard(
                width: w,
                item: item,
                onTap: () => showDishDetail(context, item),
                onAdd: () {
                  context.read<CartProvider>().add(item);
                  showSnack(context, context.trRead('Added to cart'));
                },
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Reservations
// ---------------------------------------------------------------------------

class _ReservationsTab extends StatelessWidget {
  final String userId;
  const _ReservationsTab({required this.userId});

  @override
  Widget build(BuildContext context) {
    final reservations = context.watch<ReservationProvider>().reservationsFor(userId);
    if (reservations.isEmpty) {
      return StateView(
        icon: Icons.event_available_outlined,
        title: context.tr('No reservations yet'),
        message: context.tr('Book your first table.'),
        actionLabel: context.tr('Reserve a Table'),
        onAction: () => context.go('/reservations'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in reservations)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ReservationCard(
              reservation: r,
              trailing: r.status == 'cancelled'
                  ? null
                  : Row(
                      children: [
                        AppButton(
                          label: context.tr('Cancel'),
                          variant: AppButtonVariant.outline,
                          height: 38,
                          fontSize: 10.5,
                          horizontalPadding: 16,
                          onPressed: () async {
                            await context.read<ReservationProvider>().updateStatus(r.id, 'cancelled');
                            if (context.mounted) {
                              showSnack(context, context.trRead('Reservation cancelled.'));
                            }
                          },
                        ),
                      ],
                    ),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: context.tr('Reserve a Table'),
            icon: Icons.add_rounded,
            height: 44,
            fontSize: 11,
            onPressed: () => context.go('/reservations'),
          ),
        ),
      ],
    );
  }
}
