import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models.dart';
import '../../data/seed.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/store_providers.dart';
import '../shell/app_shell.dart';

String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required field' : null;

String? _validateEmail(BuildContext context, String? v) {
  final value = (v ?? '').trim();
  if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
    return context.trRead('Please enter a valid email');
  }
  return null;
}

String? _validatePhone(BuildContext context, String? v) {
  final value = (v ?? '').trim();
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 8) return context.trRead('Please enter a valid phone number');
  return null;
}

class _FulfillmentSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _FulfillmentSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget option(String key, String label, IconData icon) {
      final selected = value == key;
      return Expanded(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onChanged(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: selected ? p.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: selected ? BrandColors.black : p.textMuted),
                  const SizedBox(width: 8),
                  Text(
                    context.tr(label),
                    style: AppType.sans(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: selected ? BrandColors.black : p.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          option('delivery', 'Delivery', Icons.delivery_dining_outlined),
          option('takeaway', 'Takeaway', Icons.shopping_bag_outlined),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cart
// ---------------------------------------------------------------------------

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 940;
    final cart = context.watch<CartProvider>();
    final french = context.isFrench;

    return Scaffold(
      backgroundColor: p.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageBanner(
              overline: context.tr('Cart'),
              title: context.tr('Your Cart'),
              imageUrl: RestaurantInfo.storyImage,
              height: 300,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 40, vertical: isMobile ? 32 : 56),
                  child: cart.isEmpty
                      ? StateView(
                          icon: Icons.shopping_bag_outlined,
                          title: context.tr('Your cart is empty'),
                          message: context.tr('Explore our menu and add your favourite dishes.'),
                          actionLabel: context.tr('Explore Menu'),
                          onAction: () => context.go('/menu'),
                        )
                      : isMobile
                          ? Column(
                              children: [
                                _CartLines(cart: cart, french: french),
                                const SizedBox(height: 24),
                                _CartSummary(cart: cart),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: _CartLines(cart: cart, french: french)),
                                const SizedBox(width: 32),
                                Expanded(flex: 2, child: _CartSummary(cart: cart)),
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

class _CartLines extends StatelessWidget {
  final CartProvider cart;
  final bool french;
  const _CartLines({required this.cart, required this.french});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Order Type').toUpperCase(),
          style: AppType.overline(size: 10, color: p.gold),
        ),
        const SizedBox(height: 12),
        _FulfillmentSelector(value: cart.fulfillment, onChanged: cart.setFulfillment),
        const SizedBox(height: 10),
        Text(
          cart.isDelivery
              ? '${context.tr('Free delivery over')} ${formatEuro(CartProvider.freeDeliveryThreshold)}'
              : context.tr('Pick up fresh from our restaurant in central Paris.'),
          style: AppType.sans(size: 12, color: p.textMuted),
        ),
        const SizedBox(height: 24),
        for (final line in cart.lines)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: AppImage(line.imageUrl, width: 84, height: 84),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.displayName(french),
                        style: AppType.serif(size: 17, color: p.textPrimary, height: 1.3),
                      ),
                      const SizedBox(height: 4),
                      Text(formatEuro(line.price), style: AppType.sans(size: 12.5, color: p.textMuted)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          QuantityStepper(
                            quantity: line.quantity,
                            size: 30,
                            onIncrement: () => cart.increment(line.itemId),
                            onDecrement: () => cart.decrement(line.itemId),
                          ),
                          const Spacer(),
                          Text(
                            formatEuro(line.lineTotal),
                            style: AppType.serif(size: 18, weight: FontWeight.w700, color: p.gold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message: context.tr('Remove'),
                  child: IconButton(
                    onPressed: () => cart.remove(line.itemId),
                    icon: Icon(Icons.delete_outline_rounded, size: 19, color: p.textMuted),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () => context.go('/menu'),
          icon: Icon(Icons.arrow_back_rounded, size: 15, color: p.gold),
          label: Text(context.tr('Continue Shopping'), style: AppType.sans(size: 12.5, color: p.gold)),
        ),
      ],
    );
  }
}

class _CartSummary extends StatefulWidget {
  final CartProvider cart;
  const _CartSummary({required this.cart});

  @override
  State<_CartSummary> createState() => _CartSummaryState();
}

class _CartSummaryState extends State<_CartSummary> {
  final _coupon = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _apply() {
    final error = widget.cart.applyCoupon(_coupon.text);
    setState(() => _error = error);
    if (error == null) {
      _coupon.clear();
      showSnack(context, context.trRead('Coupon applied!'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cart = widget.cart;
    final coupon = cart.appliedCoupon;

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Order Summary'), style: AppType.serif(size: 25, color: p.textPrimary)),
          const SizedBox(height: 20),
          _SummaryRow(label: context.tr('Subtotal'), value: formatEuro(cart.subtotal)),
          if (cart.discount > 0) ...[
            const SizedBox(height: 10),
            _SummaryRow(
              label: '${context.tr('Discount')} (${cart.couponCode})',
              value: '-${formatEuro(cart.discount)}',
              highlight: true,
            ),
          ],
          if (cart.isDelivery) ...[
            const SizedBox(height: 10),
            _SummaryRow(
              label: context.tr('Delivery Fee'),
              value: cart.deliveryFee == 0 ? context.tr('Free') : formatEuro(cart.deliveryFee),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(context.tr('Total'), style: AppType.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
              const Spacer(),
              Text(formatEuro(cart.total), style: AppType.serif(size: 26, weight: FontWeight.w700, color: p.gold)),
            ],
          ),
          const SizedBox(height: 22),
          // Coupon
          if (coupon != null)
            Row(
              children: [
                const Icon(Icons.local_offer_rounded, size: 15, color: Color(0xFF4E8A57)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${coupon.code} · ${coupon.description}',
                    style: AppType.sans(size: 12.5, weight: FontWeight.w500, color: const Color(0xFF4E8A57)),
                  ),
                ),
                TextButton(
                  onPressed: cart.removeCoupon,
                  child: Text(context.tr('Remove'), style: AppType.sans(size: 11.5, color: p.textMuted)),
                ),
              ],
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: context.tr('Coupon Code'),
                    controller: _coupon,
                    icon: Icons.local_offer_outlined,
                    onFieldSubmitted: (_) => _apply(),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: context.tr('Apply'),
                    height: 46,
                    fontSize: 11,
                    horizontalPadding: 18,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: AppType.sans(size: 11.5, color: const Color(0xFFB3261E))),
            ],
            const SizedBox(height: 8),
            Text(
              '${context.tr('Try')}: GOUT10 · PARIS20 · WELCOME15',
              style: AppType.sans(size: 11, color: p.textMuted),
            ),
          ],
          const SizedBox(height: 22),
          AppButton(
            label: context.tr('Proceed to Checkout'),
            trailingIcon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: () => context.go('/checkout'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SummaryRow({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppType.sans(size: 13, color: highlight ? const Color(0xFF4E8A57) : p.textMuted),
          ),
        ),
        Text(
          value,
          style: AppType.sans(
            size: 13,
            weight: FontWeight.w600,
            color: highlight ? const Color(0xFF4E8A57) : p.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Checkout
// ---------------------------------------------------------------------------

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _postal = TextEditingController();
  final _notes = TextEditingController();
  String _payment = 'card';
  bool _placing = false;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        _name.text = user.name;
        _email.text = user.email;
        _phone.text = user.phone;
        _address.text = user.address;
        _city.text = user.city;
        _postal.text = user.postalCode;
      }
      _prefilled = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _postal.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;
    setState(() => _placing = true);
    final order = await context.read<OrderProvider>().placeOrder(
          items: cart.lines,
          subtotal: cart.subtotal,
          discount: cart.discount,
          couponCode: cart.appliedCoupon?.code ?? '',
          deliveryFee: cart.deliveryFee,
          total: cart.total,
          fulfillment: cart.fulfillment,
          paymentMethod: _payment,
          customerName: _name.text.trim(),
          email: _email.text.trim().toLowerCase(),
          phone: _phone.text.trim(),
          address: cart.isDelivery ? _address.text.trim() : '',
          city: cart.isDelivery ? _city.text.trim() : '',
          postalCode: cart.isDelivery ? _postal.text.trim() : '',
          notes: _notes.text.trim(),
          userId: context.read<AuthProvider>().user?.id,
        );
    cart.clear();
    if (!mounted) return;
    context.go('/order-confirmation/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 960;
    final cart = context.watch<CartProvider>();
    final isDelivery = cart.isDelivery;

    if (cart.isEmpty) {
      return Scaffold(
        backgroundColor: p.background,
        body: Column(
          children: [
            const PageBanner(
              overline: 'Checkout',
              title: 'Checkout',
              imageUrl: RestaurantInfo.storyImage,
              height: 280,
            ),
            StateView(
              icon: Icons.shopping_bag_outlined,
              title: context.tr('Your cart is empty'),
              message: context.tr('Explore our menu and add your favourite dishes.'),
              actionLabel: context.tr('Explore Menu'),
              onAction: () => context.go('/menu'),
            ),
          ],
        ),
      );
    }

    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(number: '01', title: context.tr('Order Type')),
          _FulfillmentSelector(value: cart.fulfillment, onChanged: cart.setFulfillment),
          const SizedBox(height: 30),
          _StepTitle(number: '02', title: context.tr('Customer Information')),
          AppTextField(label: context.tr('Full Name'), controller: _name, icon: Icons.person_outline, validator: _required),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: context.tr('Email'),
                  controller: _email,
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => _validateEmail(context, v),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AppTextField(
                  label: context.tr('Phone Number'),
                  controller: _phone,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) => _validatePhone(context, v),
                ),
              ),
            ],
          ),
          if (isDelivery) ...[
            const SizedBox(height: 14),
            AppTextField(label: context.tr('Street Address'), controller: _address, icon: Icons.home_outlined, validator: _required),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: AppTextField(label: context.tr('City'), controller: _city, validator: _required),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: AppTextField(label: context.tr('Postal Code'), controller: _postal, validator: _required),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          AppTextField(label: '${context.tr('Order Notes')} (${context.tr('Optional')})', controller: _notes, maxLines: 3),
          const SizedBox(height: 30),
          _StepTitle(number: '03', title: context.tr('Payment Method')),
          _PaymentOption(
            selected: _payment == 'card',
            icon: Icons.credit_card_rounded,
            title: context.tr('Credit Card'),
            subtitle: 'Visa · Mastercard · Amex',
            onTap: () => setState(() => _payment = 'card'),
          ),
          const SizedBox(height: 10),
          _PaymentOption(
            selected: _payment == 'cash',
            icon: Icons.payments_outlined,
            title: context.tr('Cash on Delivery'),
            subtitle: context.tr('Pay in cash when your order arrives.'),
            onTap: () => setState(() => _payment = 'cash'),
          ),
          if (_payment == 'card') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 14, color: p.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.tr('Card details are collected securely on delivery confirmation in this demo.'),
                    style: AppType.sans(size: 11.5, color: p.textMuted, height: 1.5),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 30),
          AppButton(
            label: '${context.tr('Place Order')} · ${formatEuro(cart.total)}',
            icon: Icons.check_rounded,
            expand: true,
            height: 56,
            loading: _placing,
            onPressed: _placing ? null : _placeOrder,
          ),
        ],
      ),
    );

    final summary = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Order Summary'), style: AppType.serif(size: 24, color: p.textPrimary)),
          const SizedBox(height: 18),
          for (final line in cart.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(2)),
                    child: Text(
                      '${line.quantity}×',
                      style: AppType.sans(size: 11.5, weight: FontWeight.w600, color: p.gold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      line.displayName(context.isFrench),
                      style: AppType.sans(size: 13, color: p.textPrimary, height: 1.45),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(formatEuro(line.lineTotal), style: AppType.sans(size: 13, color: p.textPrimary)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 14),
          _SummaryRow(label: context.tr('Subtotal'), value: formatEuro(cart.subtotal)),
          if (cart.discount > 0) ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: '${context.tr('Discount')} (${cart.couponCode})',
              value: '-${formatEuro(cart.discount)}',
              highlight: true,
            ),
          ],
          if (cart.isDelivery) ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: context.tr('Delivery Fee'),
              value: cart.deliveryFee == 0 ? context.tr('Free') : formatEuro(cart.deliveryFee),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(context.tr('Total'), style: AppType.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
              const Spacer(),
              Text(formatEuro(cart.total), style: AppType.serif(size: 25, weight: FontWeight.w700, color: p.gold)),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageBanner(
              overline: context.tr('Checkout'),
              title: context.tr('Checkout'),
              imageUrl: RestaurantInfo.heroImage,
              height: 280,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 40, vertical: isMobile ? 32 : 56),
                  child: isMobile
                      ? Column(children: [form, const SizedBox(height: 28), summary])
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: form),
                            const SizedBox(width: 40),
                            Expanded(flex: 4, child: summary),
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

class _StepTitle extends StatelessWidget {
  final String number;
  final String title;
  const _StepTitle({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Text(number, style: AppType.serif(size: 24, weight: FontWeight.w700, color: p.gold)),
          const SizedBox(width: 12),
          Text(title, style: AppType.serif(size: 22, color: p.textPrimary)),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.55) : p.surface,
            border: Border.all(color: selected ? p.gold : p.border, width: selected ? 1.3 : 1),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: selected ? p.gold : p.textMuted),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppType.sans(size: 13.5, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppType.sans(size: 11.5, color: p.textMuted)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? p.gold : p.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Order confirmation
// ---------------------------------------------------------------------------

class OrderConfirmationScreen extends StatelessWidget {
  final String orderId;
  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 800;
    final order = context.watch<OrderProvider>().byId(orderId);

    if (order == null) {
      return Scaffold(
        backgroundColor: p.background,
        body: Column(
          children: [
            const PageBanner(
              overline: 'Order Confirmed',
              title: 'Order Confirmed',
              imageUrl: RestaurantInfo.storyImage,
              height: 280,
            ),
            StateView(
              icon: Icons.receipt_long_outlined,
              title: context.tr('Order not found'),
              message: context.tr('Your order history will appear here.'),
              actionLabel: context.tr('Back to Menu'),
              onAction: () => context.go('/menu'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageBanner(
              overline: context.tr('Order Confirmed'),
              title: context.tr('Order Confirmed'),
              imageUrl: RestaurantInfo.chefSpecialImage,
              height: 300,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 40, vertical: isMobile ? 32 : 56),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.goldSoft.withValues(alpha: 0.7),
                          border: Border.all(color: p.gold, width: 1.5),
                        ),
                        child: Icon(Icons.check_rounded, color: p.gold, size: 38),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        context.tr('Thank you! Your order has been received.'),
                        textAlign: TextAlign.center,
                        style: AppType.serif(size: isMobile ? 26 : 34, color: p.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('Order Number'),
                        style: AppType.overline(size: 9.5, color: p.gold),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        order.orderNumber,
                        style: AppType.serif(size: 22, weight: FontWeight.w700, color: p.textPrimary, letterSpacing: 1),
                      ),
                      const SizedBox(height: 28),
                      OrderSummaryCard(order: order),
                      const SizedBox(height: 26),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          AppButton(
                            label: context.tr('Track Order'),
                            icon: Icons.local_shipping_outlined,
                            onPressed: () => context.go('/track/${order.id}'),
                          ),
                          AppButton(
                            label: context.tr('Back to Menu'),
                            variant: AppButtonVariant.outline,
                            onPressed: () => context.go('/menu'),
                          ),
                        ],
                      ),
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

/// Full order summary used on confirmation, tracking and account screens.
class OrderSummaryCard extends StatelessWidget {
  final Order order;
  final bool showStatus;
  const OrderSummaryCard({super.key, required this.order, this.showStatus = false});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final french = context.isFrench;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.tr('Order Summary'), style: AppType.serif(size: 22, color: p.textPrimary)),
              ),
              if (showStatus) OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${formatDateTime(order.createdAt)} · ${context.tr(order.fulfillment == 'takeaway' ? 'Takeaway' : 'Delivery')} · ${context.tr(order.paymentMethod == 'cash' ? 'Cash on Delivery' : 'Credit Card')}',
            style: AppType.sans(size: 12, color: p.textMuted),
          ),
          const SizedBox(height: 18),
          for (final line in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${line.quantity}×', style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.gold)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(line.displayName(french), style: AppType.sans(size: 13.5, color: p.textPrimary, height: 1.45)),
                  ),
                  const SizedBox(width: 8),
                  Text(formatEuro(line.lineTotal), style: AppType.sans(size: 13.5, color: p.textPrimary)),
                ],
              ),
            ),
          const SizedBox(height: 6),
          const Divider(),
          const SizedBox(height: 12),
          _SummaryRow(label: context.tr('Subtotal'), value: formatEuro(order.subtotal)),
          if (order.discount > 0) ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: '${context.tr('Discount')} (${order.couponCode})',
              value: '-${formatEuro(order.discount)}',
              highlight: true,
            ),
          ],
          if (order.fulfillment == 'delivery') ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: context.tr('Delivery Fee'),
              value: order.deliveryFee == 0 ? context.tr('Free') : formatEuro(order.deliveryFee),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(context.tr('Total'), style: AppType.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
              const Spacer(),
              Text(formatEuro(order.total), style: AppType.serif(size: 24, weight: FontWeight.w700, color: p.gold)),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 14),
          Text(order.customerName, style: AppType.sans(size: 13.5, weight: FontWeight.w600, color: p.textPrimary)),
          const SizedBox(height: 2),
          Text(
            [
              order.email,
              order.phone,
              if (order.fulfillment == 'delivery' && order.address.isNotEmpty)
                '${order.address}, ${order.postalCode} ${order.city}',
            ].join(' · '),
            style: AppType.sans(size: 12.5, color: p.textMuted, height: 1.6),
          ),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('${context.tr('Order Notes')}: ${order.notes}', style: AppType.sans(size: 12.5, color: p.textMuted, height: 1.6)),
          ],
        ],
      ),
    );
  }
}

/// Coloured status pill for orders.
class OrderStatusBadge extends StatelessWidget {
  final String status;
  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Color color;
    switch (status) {
      case 'completed':
        color = const Color(0xFF4E8A57);
        break;
      case 'cancelled':
        color = const Color(0xFFB3261E);
        break;
      case 'pending':
        color = const Color(0xFFA27B3C);
        break;
      default:
        color = p.gold;
    }
    return TagBadge(label: context.tr(Order.statusLabel(status)), color: color, filled: true);
  }
}

// ---------------------------------------------------------------------------
// Live order tracking
// ---------------------------------------------------------------------------

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 860;
    final order = context.watch<OrderProvider>().byId(orderId);

    if (order == null) {
      return Scaffold(
        backgroundColor: p.background,
        body: Column(
          children: [
            const PageBanner(overline: 'Order Tracking', title: 'Order Tracking', imageUrl: RestaurantInfo.heroImage, height: 280),
            StateView(
              icon: Icons.local_shipping_outlined,
              title: context.tr('Order not found'),
              message: context.tr('Your order history will appear here.'),
              actionLabel: context.tr('Back to Home'),
              onAction: () => context.go('/'),
            ),
            const AppFooter(),
          ],
        ),
      );
    }

    final flow = order.flow;
    final current = order.cancelled ? -1 : order.progressIndex;

    final timeline = Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.tr('Order Status'), style: AppType.serif(size: 22, color: p.textPrimary)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF4E8A57).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF4E8A57), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(context.tr('Updated live'), style: AppType.sans(size: 10.5, weight: FontWeight.w600, color: const Color(0xFF4E8A57))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (order.status == 'cancelled')
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFB3261E).withValues(alpha: 0.08), border: Border.all(color: const Color(0xFFB3261E).withValues(alpha: 0.3))),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, color: Color(0xFFB3261E), size: 18),
                  const SizedBox(width: 10),
                  Text(context.tr('This order was cancelled.'), style: AppType.sans(size: 13, color: const Color(0xFFB3261E))),
                ],
              ),
            )
          else
            for (var i = 0; i < flow.length; i++)
              _TimelineStep(
                label: context.tr(Order.statusLabel(flow[i])),
                done: i <= current,
                active: i == current,
                isLast: i == flow.length - 1,
              ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            PageBanner(
              overline: context.tr('Order Tracking'),
              title: order.orderNumber,
              subtitle: '${context.tr('Order Status')}: ${context.tr(Order.statusLabel(order.status))}',
              imageUrl: RestaurantInfo.chefSpecialImage2,
              height: 300,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 40, vertical: isMobile ? 32 : 56),
                  child: isMobile
                      ? Column(children: [timeline, const SizedBox(height: 24), OrderSummaryCard(order: order)])
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 4, child: timeline),
                            const SizedBox(width: 28),
                            Expanded(flex: 6, child: OrderSummaryCard(order: order)),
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

class _TimelineStep extends StatelessWidget {
  final String label;
  final bool done;
  final bool active;
  final bool isLast;

  const _TimelineStep({
    required this.label,
    required this.done,
    required this.active,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: active ? 22 : 18,
                height: active ? 22 : 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? p.gold : Colors.transparent,
                  border: Border.all(color: done ? p.gold : p.border, width: 2),
                ),
                child: done
                    ? Icon(Icons.check_rounded, size: active ? 14 : 10, color: BrandColors.black)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: done ? p.gold.withValues(alpha: 0.6) : p.border),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 26, top: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppType.sans(
                      size: 13.5,
                      weight: active ? FontWeight.w700 : FontWeight.w500,
                      color: done ? p.textPrimary : p.textMuted,
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(height: 4),
                    Text(
                      orderActiveHint(label),
                      style: AppType.sans(size: 11.5, color: p.textMuted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String orderActiveHint(String status) {
    switch (status) {
      case 'Pending':
        return 'We are confirming your order.';
      case 'Confirmed':
        return 'The kitchen has received your order.';
      case 'Preparing':
        return 'Your dishes are being prepared fresh.';
      case 'Out for Delivery':
        return 'Your order is on its way.';
      case 'Ready for Pickup':
        return 'Your order is ready to collect.';
      case 'Completed':
        return 'Bon appétit!';
      default:
        return '';
    }
  }
}
