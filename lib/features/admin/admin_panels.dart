import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/database.dart';
import '../../data/models.dart';
import '../../state/auth_provider.dart';
import '../../state/store_providers.dart';
import '../cart/cart_screens.dart';
import '../reservations/reservations_screen.dart';

String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required field' : null;

class _Panel extends StatelessWidget {
  final String title;
  final Widget? action;
  final Widget child;

  const _Panel({required this.title, this.action, required this.child});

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
          Row(
            children: [
              Expanded(child: Text(context.tr(title), style: AppType.serif(size: 22, color: p.textPrimary))),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterPill({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? BrandColors.black : Colors.transparent,
            border: Border.all(color: selected ? BrandColors.black : p.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            label,
            style: AppType.sans(
              size: 11.5,
              weight: FontWeight.w600,
              color: selected ? p.gold : p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu management
// ---------------------------------------------------------------------------

class AdminMenuPanel extends StatefulWidget {
  const AdminMenuPanel({super.key});

  @override
  State<AdminMenuPanel> createState() => _AdminMenuPanelState();
}

class _AdminMenuPanelState extends State<AdminMenuPanel> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final menu = context.watch<MenuProvider>();
    final french = context.isFrench;
    final items = menu.items.where((m) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) || m.nameFr.toLowerCase().contains(q);
    }).toList();

    return _Panel(
      title: '${context.tr('Menu Management')} (${menu.items.length})',
      action: AppButton(
        label: context.tr('Add Menu Item'),
        icon: Icons.add_rounded,
        height: 42,
        fontSize: 11,
        horizontalPadding: 16,
        onPressed: () => showDialog<void>(context: context, builder: (_) => const _MenuItemDialog()),
      ),
      child: Column(
        children: [
          AppTextField(
            label: context.tr('Search dishes...'),
            icon: Icons.search_rounded,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            StateView(
              icon: Icons.restaurant_menu_rounded,
              title: context.tr('No menu items'),
              message: context.tr('Add your first dish to get started.'),
              compact: true,
            )
          else
            for (final item in items)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.background, border: Border.all(color: p.border)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: AppImage(item.imageUrl, width: 76, height: 76),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayName(french),
                            style: AppType.serif(size: 17, color: p.textPrimary, height: 1.3),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${context.tr(item.category.label)} · ${formatEuro(item.price)} · ${item.rating.toStringAsFixed(1)} ★ (${item.reviewCount})',
                            style: AppType.sans(size: 11.5, color: p.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              TagBadge(
                                label: context.tr(item.isAvailable ? 'Available' : 'Unavailable'),
                                color: item.isAvailable ? const Color(0xFF4E8A57) : const Color(0xFFB3261E),
                              ),
                              if (item.isPopular) TagBadge(label: context.tr('Popular'), color: p.gold),
                              if (item.isRecommended) TagBadge(label: context.tr('Recommended'), color: p.gold),
                              if (item.isChefSpecial) TagBadge(label: context.tr("Chef's Special"), color: p.gold),
                              if (item.isVegetarian) const TagBadge(label: 'Veg', color: Color(0xFF4E8A57)),
                              if (item.isVegan) const TagBadge(label: 'Vegan', color: Color(0xFF3F7D53)),
                              if (item.isGlutenFree) const TagBadge(label: 'GF', color: Color(0xFFA27B3C)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      children: [
                        Switch(
                          value: item.isAvailable,
                          activeThumbColor: p.gold,
                          onChanged: (v) => context.read<MenuProvider>().updateItem(item.copyWith(isAvailable: v)),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: context.tr('Edit'),
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => _MenuItemDialog(item: item),
                              ),
                              icon: Icon(Icons.edit_outlined, size: 19, color: p.textMuted),
                            ),
                            IconButton(
                              tooltip: context.tr('Delete'),
                              onPressed: () => _confirmDelete(context, item),
                              icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFB3261E)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, MenuItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.trRead('Delete this dish?'), style: AppType.serif(size: 22)),
        content: Text(
          '${item.name}\n${context.trRead('This action cannot be undone.')}',
          style: AppType.sans(size: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.trRead('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.trRead('Delete'), style: const TextStyle(color: Color(0xFFB3261E))),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<MenuProvider>().deleteItem(item.id);
    }
  }
}

class _MenuItemDialog extends StatefulWidget {
  final MenuItem? item;
  const _MenuItemDialog({this.item});

  @override
  State<_MenuItemDialog> createState() => _MenuItemDialogState();
}

class _MenuItemDialogState extends State<_MenuItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _nameFr;
  late final TextEditingController _desc;
  late final TextEditingController _descFr;
  late final TextEditingController _price;
  late final TextEditingController _image;
  late final TextEditingController _ingredients;
  late final TextEditingController _calories;
  late MenuCategory _category;
  late bool _available;
  late bool _popular;
  late bool _recommended;
  late bool _special;
  late bool _veg;
  late bool _vegan;
  late bool _gf;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    _name = TextEditingController(text: it?.name ?? '');
    _nameFr = TextEditingController(text: it?.nameFr ?? '');
    _desc = TextEditingController(text: it?.description ?? '');
    _descFr = TextEditingController(text: it?.descriptionFr ?? '');
    _price = TextEditingController(text: it == null ? '' : it.price.toString());
    _image = TextEditingController(text: it?.imageUrl ?? '');
    _ingredients = TextEditingController(text: it?.ingredients.join(', ') ?? '');
    _calories = TextEditingController(text: it == null || it.calories == 0 ? '' : '${it.calories}');
    _category = it?.category ?? MenuCategory.mains;
    _available = it?.isAvailable ?? true;
    _popular = it?.isPopular ?? false;
    _recommended = it?.isRecommended ?? false;
    _special = it?.isChefSpecial ?? false;
    _veg = it?.isVegetarian ?? false;
    _vegan = it?.isVegan ?? false;
    _gf = it?.isGlutenFree ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFr.dispose();
    _desc.dispose();
    _descFr.dispose();
    _price.dispose();
    _image.dispose();
    _ingredients.dispose();
    _calories.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final existing = widget.item;
    final ingredients = _ingredients.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final item = MenuItem(
      id: existing?.id ?? LocalDatabase.newId('dish'),
      name: _name.text.trim(),
      nameFr: _nameFr.text.trim(),
      description: _desc.text.trim(),
      descriptionFr: _descFr.text.trim(),
      price: double.tryParse(_price.text.replaceAll(',', '.')) ?? 0,
      category: _category,
      imageUrl: _image.text.trim(),
      rating: existing?.rating ?? 4.5,
      reviewCount: existing?.reviewCount ?? 0,
      isPopular: _popular,
      isRecommended: _recommended,
      isChefSpecial: _special,
      isVegetarian: _veg,
      isVegan: _vegan,
      isGlutenFree: _gf,
      isAvailable: _available,
      ingredients: ingredients,
      calories: int.tryParse(_calories.text.trim()) ?? 0,
    );
    final provider = context.read<MenuProvider>();
    if (widget.item == null) {
      await provider.addItem(item);
    } else {
      await provider.updateItem(item);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, context.trRead('Menu item saved.'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 760;
    final p = context.palette;
    final content = SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(label: context.tr('Dish Name (English)'), controller: _name, validator: _req),
            const SizedBox(height: 12),
            AppTextField(label: context.tr('Dish Name (French)'), controller: _nameFr),
            const SizedBox(height: 12),
            AppTextField(label: context.tr('Description (English)'), controller: _desc, maxLines: 2, validator: _req),
            const SizedBox(height: 12),
            AppTextField(label: context.tr('Description (French)'), controller: _descFr, maxLines: 2),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<MenuCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(labelText: context.tr('Category')),
                    dropdownColor: p.surface,
                    items: [
                      for (final c in MenuCategory.values)
                        DropdownMenuItem(value: c, child: Text(context.tr(c.label))),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: '${context.tr('Price')} (€)',
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final value = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (value == null || value <= 0) return 'Enter a valid price';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: context.tr('Calories'),
                    controller: _calories,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(label: context.tr('Image URL'), controller: _image, icon: Icons.image_outlined, validator: _req),
            const SizedBox(height: 12),
            AppTextField(label: context.tr('Ingredients (comma separated)'), controller: _ingredients, maxLines: 2),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SwitchPill(label: context.tr('Available'), value: _available, onChanged: (v) => setState(() => _available = v)),
                _SwitchPill(label: context.tr('Popular'), value: _popular, onChanged: (v) => setState(() => _popular = v)),
                _SwitchPill(label: context.tr('Recommended'), value: _recommended, onChanged: (v) => setState(() => _recommended = v)),
                _SwitchPill(label: context.tr("Chef's Special"), value: _special, onChanged: (v) => setState(() => _special = v)),
                _SwitchPill(label: context.tr('Vegetarian'), value: _veg, onChanged: (v) => setState(() => _veg = v)),
                _SwitchPill(label: context.tr('Vegan'), value: _vegan, onChanged: (v) => setState(() => _vegan = v)),
                _SwitchPill(label: context.tr('Gluten-Free'), value: _gf, onChanged: (v) => setState(() => _gf = v)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: context.tr('Cancel'),
                    variant: AppButtonVariant.outline,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: context.tr('Save'),
                    icon: Icons.save_outlined,
                    expand: true,
                    loading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 720 : 480, maxHeight: MediaQuery.of(context).size.height * 0.9),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(widget.item == null ? 'Add Menu Item' : 'Edit Menu Item'),
                      style: AppType.serif(size: 25, color: p.textPrimary),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Close'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchPill extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchPill({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: value ? p.gold.withValues(alpha: 0.16) : Colors.transparent,
            border: Border.all(color: value ? p.gold : p.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(value ? Icons.check_rounded : Icons.add_rounded, size: 14, color: value ? p.gold : p.textMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppType.sans(
                  size: 11.5,
                  weight: FontWeight.w500,
                  color: value ? p.textPrimary : p.textMuted,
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
// Orders
// ---------------------------------------------------------------------------

class AdminOrdersPanel extends StatefulWidget {
  const AdminOrdersPanel({super.key});

  @override
  State<AdminOrdersPanel> createState() => _AdminOrdersPanelState();
}

class _AdminOrdersPanelState extends State<AdminOrdersPanel> {
  String _filter = 'all';

  static const List<String> _filters = [
    'all',
    'pending',
    'confirmed',
    'preparing',
    'out_for_delivery',
    'ready_for_pickup',
    'completed',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final orders = context.watch<OrderProvider>().all;
    final french = context.isFrench;
    final filtered = _filter == 'all' ? orders : orders.where((o) => o.status == _filter).toList();

    return _Panel(
      title: '${context.tr('Orders')} (${filtered.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in _filters)
                _FilterPill(
                  label: context.tr(f == 'all' ? 'All' : Order.statusLabel(f)),
                  selected: _filter == f,
                  onTap: () => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            StateView(
              icon: Icons.receipt_long_outlined,
              title: context.tr('No orders'),
              message: context.tr('New orders will appear here.'),
              compact: true,
            )
          else
            for (final o in filtered)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: p.background, border: Border.all(color: p.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.orderNumber, style: AppType.serif(size: 19, color: p.textPrimary)),
                              const SizedBox(height: 3),
                              Text(
                                '${formatDateTime(o.createdAt)} · ${context.tr(o.fulfillment == 'takeaway' ? 'Takeaway' : 'Delivery')} · ${context.tr(o.paymentMethod == 'cash' ? 'Cash on Delivery' : 'Credit Card')}',
                                style: AppType.sans(size: 11.5, color: p.textMuted),
                              ),
                            ],
                          ),
                        ),
                        OrderStatusBadge(status: o.status),
                        const SizedBox(width: 6),
                        PopupMenuButton<String>(
                          tooltip: context.tr('Update Status'),
                          icon: Icon(Icons.more_vert_rounded, color: p.textMuted, size: 20),
                          color: p.surface,
                          onSelected: (status) async {
                            await context.read<OrderProvider>().updateStatus(o.id, status);
                            if (context.mounted) showSnack(context, context.trRead('Status updated.'));
                          },
                          itemBuilder: (_) => [
                            for (final s in [...o.flow, 'cancelled'])
                              PopupMenuItem(
                                value: s,
                                child: Row(
                                  children: [
                                    Icon(
                                      s == o.status ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                      size: 16,
                                      color: s == o.status ? p.gold : p.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(context.trRead(Order.statusLabel(s))),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${o.customerName} · ${o.email} · ${o.phone}',
                      style: AppType.sans(size: 12.5, color: p.textPrimary, weight: FontWeight.w500),
                    ),
                    if (o.fulfillment == 'delivery' && o.address.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text('${o.address}, ${o.postalCode} ${o.city}', style: AppType.sans(size: 12, color: p.textMuted)),
                      ),
                    const SizedBox(height: 10),
                    for (final line in o.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Text('${line.quantity}×', style: AppType.sans(size: 12, weight: FontWeight.w600, color: p.gold)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(line.displayName(french), style: AppType.sans(size: 12.5, color: p.textPrimary)),
                            ),
                            Text(formatEuro(line.lineTotal), style: AppType.sans(size: 12, color: p.textMuted)),
                          ],
                        ),
                      ),
                    if (o.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${context.tr('Order Notes')}: ${o.notes}', style: AppType.sans(size: 12, color: p.textMuted)),
                      ),
                    const SizedBox(height: 10),
                    const Divider(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (o.couponCode.isNotEmpty)
                          Text('${o.couponCode} · -${formatEuro(o.discount)}', style: AppType.sans(size: 11.5, color: const Color(0xFF4E8A57))),
                        const Spacer(),
                        Text(context.tr('Total'), style: AppType.sans(size: 12.5, color: p.textMuted)),
                        const SizedBox(width: 8),
                        Text(formatEuro(o.total), style: AppType.serif(size: 20, weight: FontWeight.w700, color: p.gold)),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reservations
// ---------------------------------------------------------------------------

class AdminReservationsPanel extends StatefulWidget {
  const AdminReservationsPanel({super.key});

  @override
  State<AdminReservationsPanel> createState() => _AdminReservationsPanelState();
}

class _AdminReservationsPanelState extends State<AdminReservationsPanel> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final reservations = context.watch<ReservationProvider>().all;
    final filtered = _filter == 'all' ? reservations : reservations.where((r) => r.status == _filter).toList();

    return _Panel(
      title: '${context.tr('Reservations')} (${filtered.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in [
                ('all', 'All'),
                ('pending', 'Pending'),
                ('confirmed', 'Confirmed'),
                ('cancelled', 'Cancelled'),
              ])
                _FilterPill(
                  label: context.tr(f.$2),
                  selected: _filter == f.$1,
                  onTap: () => setState(() => _filter = f.$1),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            StateView(
              icon: Icons.event_available_outlined,
              title: context.tr('No reservations'),
              message: context.tr('New reservations will appear here.'),
              compact: true,
            )
          else
            for (final r in filtered)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ReservationCard(
                  reservation: r,
                  showCustomer: true,
                  trailing: r.status == 'pending'
                      ? Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            AppButton(
                              label: context.tr('Approve'),
                              icon: Icons.check_rounded,
                              height: 38,
                              fontSize: 10.5,
                              horizontalPadding: 16,
                              onPressed: () => _setStatus(r.id, 'confirmed'),
                            ),
                            AppButton(
                              label: context.tr('Decline'),
                              variant: AppButtonVariant.outline,
                              height: 38,
                              fontSize: 10.5,
                              horizontalPadding: 16,
                              onPressed: () => _setStatus(r.id, 'cancelled'),
                            ),
                          ],
                        )
                      : r.status == 'confirmed'
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: AppButton(
                                label: context.tr('Cancel'),
                                variant: AppButtonVariant.outline,
                                height: 38,
                                fontSize: 10.5,
                                horizontalPadding: 16,
                                onPressed: () => _setStatus(r.id, 'cancelled'),
                              ),
                            )
                          : null,
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _setStatus(String id, String status) async {
    await context.read<ReservationProvider>().updateStatus(id, status);
    if (mounted) showSnack(context, context.trRead('Status updated.'));
  }
}

// ---------------------------------------------------------------------------
// Promotions
// ---------------------------------------------------------------------------

class AdminPromotionsPanel extends StatelessWidget {
  const AdminPromotionsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final admin = context.watch<AdminProvider>();

    return _Panel(
      title: '${context.tr('Promotions')} (${admin.coupons.length})',
      action: AppButton(
        label: context.tr('Add Promotion'),
        icon: Icons.add_rounded,
        height: 42,
        fontSize: 11,
        horizontalPadding: 16,
        onPressed: () => showDialog<void>(context: context, builder: (_) => const _CouponDialog()),
      ),
      child: admin.coupons.isEmpty
          ? StateView(
              icon: Icons.local_offer_outlined,
              title: context.tr('No promotions'),
              message: context.tr('Create a coupon to boost orders.'),
              compact: true,
            )
          : Column(
              children: [
                for (final c in admin.coupons)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: p.background, border: Border.all(color: p.border)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.6),
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: p.gold.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            c.code,
                            style: AppType.sans(size: 12.5, weight: FontWeight.w700, color: p.gold, letterSpacing: 1),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.type == 'percent' ? '${c.value.toStringAsFixed(0)}% ${context.tr('off')} · ${c.description}' : '€${c.value.toStringAsFixed(0)} ${context.tr('off')} · ${c.description}',
                                style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${context.tr('Min. Order')}: ${formatEuro(c.minOrder)}',
                                style: AppType.sans(size: 11.5, color: p.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: c.active,
                          activeThumbColor: p.gold,
                          onChanged: (v) => admin.saveCoupon(c.copyWith(active: v)),
                        ),
                        IconButton(
                          tooltip: context.tr('Edit'),
                          onPressed: () => showDialog<void>(context: context, builder: (_) => _CouponDialog(coupon: c)),
                          icon: Icon(Icons.edit_outlined, size: 19, color: p.textMuted),
                        ),
                        IconButton(
                          tooltip: context.tr('Delete'),
                          onPressed: () => _deleteCoupon(context, c),
                          icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFB3261E)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _deleteCoupon(BuildContext context, Coupon coupon) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.trRead('Delete this promotion?'), style: AppType.serif(size: 22)),
        content: Text(coupon.code, style: AppType.sans(size: 13.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.trRead('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.trRead('Delete'), style: const TextStyle(color: Color(0xFFB3261E))),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AdminProvider>().deleteCoupon(coupon.code);
    }
  }
}

class _CouponDialog extends StatefulWidget {
  final Coupon? coupon;
  const _CouponDialog({this.coupon});

  @override
  State<_CouponDialog> createState() => _CouponDialogState();
}

class _CouponDialogState extends State<_CouponDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _description;
  late final TextEditingController _value;
  late final TextEditingController _minOrder;
  late String _type;
  late bool _active;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.coupon;
    _code = TextEditingController(text: c?.code ?? '');
    _description = TextEditingController(text: c?.description ?? '');
    _value = TextEditingController(text: c == null ? '' : c.value.toStringAsFixed(0));
    _minOrder = TextEditingController(text: c == null ? '0' : c.minOrder.toStringAsFixed(0));
    _type = c?.type ?? 'percent';
    _active = c?.active ?? true;
  }

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    _value.dispose();
    _minOrder.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    await context.read<AdminProvider>().saveCoupon(
          Coupon(
            code: _code.text.trim().toUpperCase(),
            type: _type,
            value: double.tryParse(_value.text.replaceAll(',', '.')) ?? 0,
            minOrder: double.tryParse(_minOrder.text.replaceAll(',', '.')) ?? 0,
            description: _description.text.trim(),
            active: _active,
          ),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, context.trRead('Promotion saved.'));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Add Promotion'), style: AppType.serif(size: 25, color: p.textPrimary)),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: context.tr('Code'),
                    controller: _code,
                    enabled: widget.coupon == null,
                    validator: _req,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(label: context.tr('Description (English)'), controller: _description, validator: _req),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _type,
                          decoration: InputDecoration(labelText: context.tr('Type')),
                          dropdownColor: p.surface,
                          items: [
                            DropdownMenuItem(value: 'percent', child: Text(context.tr('Percentage'))),
                            DropdownMenuItem(value: 'fixed', child: Text(context.tr('Fixed Amount'))),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _type = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: _type == 'percent' ? '${context.tr('Value')} (%)' : '${context.tr('Value')} (€)',
                          controller: _value,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            final val = double.tryParse((v ?? '').replaceAll(',', '.'));
                            if (val == null || val <= 0) return 'Enter a valid value';
                            if (_type == 'percent' && val > 100) return 'Max 100';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: '${context.tr('Min. Order')} (€)',
                    controller: _minOrder,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 12),
                  _SwitchPill(label: context.tr('Active'), value: _active, onChanged: (v) => setState(() => _active = v)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: context.tr('Cancel'),
                          variant: AppButtonVariant.outline,
                          expand: true,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: context.tr('Save'),
                          icon: Icons.save_outlined,
                          expand: true,
                          loading: _saving,
                          onPressed: _saving ? null : _save,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Customers
// ---------------------------------------------------------------------------

class AdminCustomersPanel extends StatelessWidget {
  const AdminCustomersPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final customers = context.watch<AuthProvider>().customers;
    final orders = context.watch<OrderProvider>().all;
    final admin = context.watch<AdminProvider>();

    return Column(
      children: [
        _Panel(
          title: '${context.tr('Customers')} (${customers.length})',
          child: customers.isEmpty
              ? StateView(
                  icon: Icons.people_outline_rounded,
                  title: context.tr('No customers'),
                  message: context.tr('Registered customers will appear here.'),
                  compact: true,
                )
              : Column(
                  children: [
                    for (final c in customers)
                      Builder(builder: (context) {
                        final userOrders = orders.where((o) => o.userId == c.id || o.email == c.email).toList();
                        final spent = userOrders.where((o) => o.status != 'cancelled').fold<double>(0, (s, o) => s + o.total);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: p.background, border: Border.all(color: p.border)),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: p.goldSoft,
                                child: Text(
                                  c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C',
                                  style: AppType.serif(size: 17, color: p.gold),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c.name, style: AppType.sans(size: 13.5, weight: FontWeight.w600, color: p.textPrimary)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${c.email}${c.phone.isNotEmpty ? ' · ${c.phone}' : ''}',
                                      style: AppType.sans(size: 12, color: p.textMuted),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${context.tr('Joined')} ${formatDateShort(c.createdAt)}',
                                      style: AppType.sans(size: 11, color: p.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(formatEuro(spent), style: AppType.serif(size: 19, weight: FontWeight.w700, color: p.gold)),
                                  Text(
                                    '${userOrders.length} ${context.tr('orders')}',
                                    style: AppType.sans(size: 11, color: p.textMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
        ),
        const SizedBox(height: 20),
        _Panel(
          title: '${context.tr('Newsletter')} (${admin.newsletter.length})',
          child: admin.newsletter.isEmpty
              ? StateView(
                  icon: Icons.mail_outline_rounded,
                  title: context.tr('No subscribers'),
                  message: context.tr('Newsletter subscribers will appear here.'),
                  compact: true,
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in admin.newsletter)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.goldSoft.withValues(alpha: p.isDark ? 0.35 : 0.55),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.mail_outline_rounded, size: 13, color: p.gold),
                            const SizedBox(width: 6),
                            Text(e, style: AppType.sans(size: 12, color: p.textPrimary)),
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

// ---------------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------------

class AdminMessagesPanel extends StatelessWidget {
  const AdminMessagesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final admin = context.watch<AdminProvider>();
    final messages = admin.messages;

    return _Panel(
      title: '${context.tr('Messages')} (${messages.length})',
      child: messages.isEmpty
          ? StateView(
              icon: Icons.mark_email_read_outlined,
              title: context.tr('No messages'),
              message: context.tr('Messages from the contact form will appear here.'),
              compact: true,
            )
          : Column(
              children: [
                for (final m in messages)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.background,
                      border: Border.all(color: m.read ? p.border : p.gold.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(m.subject, style: AppType.serif(size: 18, color: p.textPrimary)),
                            ),
                            TagBadge(
                              label: context.tr(m.read ? 'Read' : 'Unread'),
                              color: m.read ? p.textMuted : p.gold,
                              filled: !m.read,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.name} · ${m.email} · ${formatDateTime(m.createdAt)}',
                          style: AppType.sans(size: 11.5, color: p.textMuted),
                        ),
                        const SizedBox(height: 10),
                        Text(m.message, style: AppType.sans(size: 13, color: p.textPrimary, height: 1.65)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!m.read)
                              TextButton.icon(
                                onPressed: () => admin.markRead(m.id),
                                icon: Icon(Icons.done_all_rounded, size: 15, color: p.gold),
                                label: Text(context.tr('Mark as read'), style: AppType.sans(size: 11.5, color: p.gold)),
                              ),
                            TextButton.icon(
                              onPressed: () => admin.deleteMessage(m.id),
                              icon: const Icon(Icons.delete_outline_rounded, size: 15, color: Color(0xFFB3261E)),
                              label: Text(context.tr('Delete'), style: AppType.sans(size: 11.5, color: const Color(0xFFB3261E))),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
