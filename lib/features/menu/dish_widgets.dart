import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/store_providers.dart';

const Color kDietVeg = Color(0xFF4E8A57);
const Color kDietVegan = Color(0xFF3F7D53);
const Color kDietGf = Color(0xFFA27B3C);

/// Row of dietary labels for a dish.
List<Widget> dishDietTags(BuildContext context, MenuItem item) {
  final tr = context.tr;
  return [
    if (item.isVegan)
      TagBadge(label: tr('Vegan'), color: kDietVegan, icon: Icons.eco_rounded)
    else if (item.isVegetarian)
      TagBadge(label: tr('Vegetarian'), color: kDietVeg, icon: Icons.eco_rounded),
    if (item.isGlutenFree)
      TagBadge(label: tr('Gluten-Free'), color: kDietGf, icon: Icons.no_food_outlined),
  ];
}

/// Premium food card with image, badges, rating and add-to-cart.
class DishCard extends StatefulWidget {
  final MenuItem item;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final double? width;

  const DishCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onAdd,
    this.width,
  });

  @override
  State<DishCard> createState() => _DishCardState();
}

class _DishCardState extends State<DishCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final item = widget.item;
    final french = context.isFrench;
    final fav = context.watch<FavoritesProvider>();
    final isFav = fav.isFavorite(item.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: widget.width,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: _hovered ? p.gold.withValues(alpha: 0.55) : p.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? (p.isDark ? 0.4 : 0.1) : (p.isDark ? 0.2 : 0.04)),
                blurRadius: _hovered ? 30 : 14,
                offset: Offset(0, _hovered ? 14 : 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image with badges
              ClipRRect(
                borderRadius: BorderRadius.circular(1),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered ? 1.06 : 1,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                        child: AppImage(item.imageUrl),
                      ),
                      // Subtle bottom gradient for rating pill
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x22000000), Colors.transparent, Color(0x88000000)],
                            stops: [0, 0.45, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Row(
                          children: [
                            if (item.isPopular)
                              TagBadge(
                                label: context.tr('Popular'),
                                color: p.gold,
                                filled: true,
                                icon: Icons.local_fire_department_rounded,
                              ),
                            if ((item.isChefSpecial || item.category == MenuCategory.specials) && !item.isPopular)
                              TagBadge(
                                label: context.tr("Chef's Special"),
                                color: p.gold,
                                filled: true,
                                icon: Icons.workspace_premium_rounded,
                              ),
                            if (item.isRecommended && !item.isPopular && !item.isChefSpecial)
                              TagBadge(label: context.tr('Recommended'), color: p.gold, filled: true),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: _HeartButton(
                          active: isFav,
                          onTap: () => fav.toggle(item.id),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 13, color: Color(0xFFE3C88A)),
                              const SizedBox(width: 4),
                              Text(
                                item.rating.toStringAsFixed(1),
                                style: AppType.sans(size: 11, weight: FontWeight.w600, color: Colors.white),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${item.reviewCount})',
                                style: AppType.sans(size: 10, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.displayName(french),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.serif(size: 19, color: p.textPrimary, height: 1.25),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatEuro(item.price),
                          style: AppType.serif(size: 18, weight: FontWeight.w700, color: p.gold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.displayDescription(french),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.sans(size: 12.5, color: p.textMuted, height: 1.6),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: dishDietTags(context, item),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          item.category.label.toUpperCase(),
                          style: AppType.overline(size: 9.5, color: p.gold),
                        ),
                        const Spacer(),
                        _AddButton(onPressed: widget.onAdd),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _AddButton({required this.onPressed});

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? p.gold : p.gold.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: p.gold.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 14, color: _hovered ? BrandColors.black : p.gold),
              const SizedBox(width: 4),
              Text(
                context.tr('Add to Cart'),
                style: AppType.sans(
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: _hovered ? BrandColors.black : p.gold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  const _HeartButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.tr(active ? 'Remove from favorites' : 'Add to favorites'),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: Icon(
              active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 17,
              color: active ? const Color(0xFFE06C75) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dish detail dialog
// ---------------------------------------------------------------------------

/// Opens the detailed dish view with ingredients, reviews and add-to-cart.
Future<void> showDishDetail(BuildContext context, MenuItem item) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (_) => _DishDetailDialog(itemId: item.id),
  );
}

class _DishDetailDialog extends StatefulWidget {
  final String itemId;
  const _DishDetailDialog({required this.itemId});

  @override
  State<_DishDetailDialog> createState() => _DishDetailDialogState();
}

class _DishDetailDialogState extends State<_DishDetailDialog> {
  int _quantity = 1;
  int _rating = 5;
  final TextEditingController _comment = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _addToCart(MenuItem item) async {
    context.read<CartProvider>().add(item, quantity: _quantity);
    showSnack(context, '${context.trRead('Added to cart')} · ${item.displayName(context.read<SettingsProvider>().isFrench)}');
    setState(() => _quantity = 1);
  }

  Future<void> _submitReview(MenuItem item) async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;
    if (_comment.text.trim().isEmpty) {
      showSnack(context, context.trRead('Please write a short comment.'));
      return;
    }
    setState(() => _submitting = true);
    await context.read<MenuProvider>().addReview(
          itemId: item.id,
          user: user,
          rating: _rating,
          comment: _comment.text,
        );
    if (!mounted) return;
    _comment.clear();
    setState(() {
      _submitting = false;
      _rating = 5;
    });
    showSnack(context, context.trRead('Thank you for your review!'));
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final item = menu.byId(widget.itemId);
    if (item == null) return const SizedBox.shrink();
    final p = context.palette;
    final french = context.isFrench;
    final wide = MediaQuery.of(context).size.width >= 860;
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(item.category.label.toUpperCase(), style: AppType.overline(size: 10, color: p.gold)),
            const Spacer(),
            IconButton(
              tooltip: context.tr('Close'),
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close_rounded, color: p.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(item.displayName(french), style: AppType.serif(size: wide ? 34 : 27, color: p.textPrimary)),
        const SizedBox(height: 12),
        Row(
          children: [
            StarRating(rating: item.rating, size: 16),
            const SizedBox(width: 8),
            Text(
              '${item.rating.toStringAsFixed(1)} · ${context.tr('Reviews')} (${item.reviewCount})',
              style: AppType.sans(size: 12, color: p.textMuted),
            ),
            const Spacer(),
            Text(formatEuro(item.price), style: AppType.serif(size: 26, weight: FontWeight.w700, color: p.gold)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          item.displayDescription(french),
          style: AppType.sans(size: 14, color: p.textMuted, height: 1.8),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ...dishDietTags(context, item),
          if (item.calories > 0)
            TagBadge(label: '${item.calories} ${context.tr('kcal')}', color: p.textMuted, icon: Icons.local_fire_department_outlined),
        ]),
        if (item.ingredients.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(context.tr('Ingredients').toUpperCase(), style: AppType.overline(size: 10, color: p.gold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.ingredients
                .map((ing) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: p.goldSoft.withValues(alpha: p.isDark ? 0.5 : 0.6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(ing, style: AppType.sans(size: 12, color: p.textPrimary)),
                    ))
                .toList(),
          ),
        ],
        const SizedBox(height: 28),
        const Divider(),
        const SizedBox(height: 20),
        _ReviewsSection(
          item: item,
          rating: _rating,
          commentController: _comment,
          submitting: _submitting,
          onRatingChanged: (v) => setState(() => _rating = v),
          onSubmit: () => _submitReview(item),
          onSignIn: () {
            Navigator.of(context).pop();
            GoRouter.of(context).go('/login');
          },
        ),
        const SizedBox(height: 20),
      ],
    );

    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 400,
            height: maxHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(item.imageUrl),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0x66000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (item.isPopular)
                        TagBadge(label: context.tr('Popular'), color: p.gold, filled: true, icon: Icons.local_fire_department_rounded),
                      if (item.isRecommended)
                        TagBadge(label: context.tr('Recommended'), color: p.gold, filled: true, icon: Icons.thumb_up_alt_rounded),
                      if (item.isChefSpecial)
                        TagBadge(label: context.tr("Chef's Special"), color: p.gold, filled: true, icon: Icons.workspace_premium_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Column(
                children: [
                  Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(32, 14, 32, 8), child: content)),
                  _DetailActionBar(
                    quantity: _quantity,
                    onIncrement: () => setState(() => _quantity++),
                    onDecrement: () => setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                    onAdd: () => _addToCart(item),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      body = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: AppImage(item.imageUrl),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: content,
                    ),
                  ],
                ),
              ),
            ),
            _DetailActionBar(
              quantity: _quantity,
              onIncrement: () => setState(() => _quantity++),
              onDecrement: () => setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
              onAdd: () => _addToCart(item),
            ),
          ],
        ),
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 980 : 560),
        child: body,
      ),
    );
  }
}

class _DetailActionBar extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onAdd;

  const _DetailActionBar({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          QuantityStepper(quantity: quantity, onIncrement: onIncrement, onDecrement: onDecrement, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              label: context.tr('Add to Cart'),
              icon: Icons.shopping_bag_outlined,
              expand: true,
              onPressed: onAdd,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  final MenuItem item;
  final int rating;
  final TextEditingController commentController;
  final bool submitting;
  final ValueChanged<int> onRatingChanged;
  final VoidCallback onSubmit;
  final VoidCallback onSignIn;

  const _ReviewsSection({
    required this.item,
    required this.rating,
    required this.commentController,
    required this.submitting,
    required this.onRatingChanged,
    required this.onSubmit,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final menu = context.watch<MenuProvider>();
    final auth = context.watch<AuthProvider>();
    final reviews = menu.reviewsFor(item.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${context.tr('Reviews').toUpperCase()} (${reviews.length})',
          style: AppType.overline(size: 10, color: p.gold),
        ),
        const SizedBox(height: 14),
        if (reviews.isEmpty)
          Text(context.tr('No reviews yet.'), style: AppType.sans(size: 13, color: p.textMuted))
        else
          for (final r in reviews.take(6))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: p.goldSoft,
                        child: Text(
                          r.userName.isNotEmpty ? r.userName[0].toUpperCase() : 'G',
                          style: AppType.sans(size: 12, weight: FontWeight.w600, color: p.gold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.userName, style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary)),
                            Text(formatDateShort(r.createdAt), style: AppType.sans(size: 11, color: p.textMuted)),
                          ],
                        ),
                      ),
                      StarRating(rating: r.rating.toDouble(), size: 13),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(r.comment, style: AppType.sans(size: 13, color: p.textMuted, height: 1.65)),
                ],
              ),
            ),
        const SizedBox(height: 8),
        if (auth.isLoggedIn) ...[
          Text(context.tr('Write a review'), style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('${context.tr('Your rating')}: ', style: AppType.sans(size: 12.5, color: p.textMuted)),
              RatingInput(value: rating, onChanged: onRatingChanged, size: 24),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: context.tr('Share your experience...'),
            controller: commentController,
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: context.tr('Submit Review'),
              height: 44,
              fontSize: 11.5,
              loading: submitting,
              onPressed: submitting ? null : onSubmit,
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.goldSoft.withValues(alpha: p.isDark ? 0.4 : 0.55),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Sign in to write a review.'),
                    style: AppType.sans(size: 12.5, color: p.textMuted),
                  ),
                ),
                const SizedBox(width: 10),
                AppButton(
                  label: context.tr('Sign In'),
                  height: 38,
                  fontSize: 10.5,
                  horizontalPadding: 16,
                  onPressed: onSignIn,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
