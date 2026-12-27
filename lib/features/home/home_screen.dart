import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/seed.dart';
import '../../state/cart_provider.dart';
import '../../state/store_providers.dart';
import '../menu/dish_widgets.dart';
import '../shell/app_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SingleChildScrollView(
        child: Column(
          children: const [
            _HeroSection(),
            _SignatureSection(),
            _AboutSection(),
            _ChefSpecialSection(),
            _TestimonialsSection(),
            _GalleryPreviewSection(),
            _OffersSection(),
            _NewsletterSection(),
            _ContactCtaSection(),
            AppFooter(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;
    final height = math.max(680.0, size.height);

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(RestaurantInfo.heroImage),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x66000000), Color(0xE60B0B0C)],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(isMobile ? 24 : 48, 90, isMobile ? 24 : 48, 60),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 940),
                child: _HeroEntrance(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 36, height: 1, color: p.gold),
                          const SizedBox(width: 14),
                          Flexible(
                            child: Text(
                              context.tr('MICHELIN-INSPIRED FRENCH CUISINE'),
                              textAlign: TextAlign.center,
                              style: AppType.overline(color: p.gold, size: isMobile ? 9.5 : 11.5),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Container(width: 36, height: 1, color: p.gold),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Maison du Goût',
                        textAlign: TextAlign.center,
                        style: AppType.serif(
                          size: isMobile ? 48 : 92,
                          weight: FontWeight.w600,
                          color: BrandColors.cream,
                          letterSpacing: isMobile ? 0.5 : 1.5,
                          height: 1.02,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.tr('Where Every Bite Tells a Story.'),
                        textAlign: TextAlign.center,
                        style: AppType.serif(
                          size: isMobile ? 19 : 27,
                          weight: FontWeight.w400,
                          color: p.gold,
                          height: 1.4,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Text(
                          context.tr('Parisian soul. Modern elegance.'),
                          textAlign: TextAlign.center,
                          style: AppType.sans(
                            size: isMobile ? 13 : 14.5,
                            color: BrandColors.cream.withValues(alpha: 0.78),
                            height: 1.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          AppButton(
                            label: context.tr('Book a Table'),
                            trailingIcon: Icons.arrow_forward_rounded,
                            height: 54,
                            horizontalPadding: 32,
                            onPressed: () => context.go('/reservations'),
                          ),
                          AppButton(
                            label: context.tr('Explore Menu'),
                            variant: AppButtonVariant.outlineLight,
                            height: 54,
                            horizontalPadding: 32,
                            onPressed: () => context.go('/menu'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 26,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  context.tr('Scroll').toUpperCase(),
                  style: AppType.overline(size: 9, color: BrandColors.cream.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 8),
                Container(width: 1, height: 34, color: p.gold.withValues(alpha: 0.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroEntrance extends StatelessWidget {
  final Widget child;
  const _HeroEntrance({required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 26), child: child),
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Signature dishes
// ---------------------------------------------------------------------------

class _SignatureSection extends StatelessWidget {
  const _SignatureSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 700;
    final menu = context.watch<MenuProvider>();
    final items = menu.signature;

    return Container(
      color: p.background,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            children: [
              Reveal(
                child: SectionHeading(
                  overline: context.tr('Signature Dishes'),
                  title: context.tr('Crafted with Passion'),
                  subtitle: context.tr('A selection of our guests\' most loved creations, prepared à la minute.'),
                ),
              ),
              const SizedBox(height: 44),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 1040 ? 3 : (c.maxWidth >= 660 ? 2 : 1);
                  const spacing = 24.0;
                  final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 28,
                    children: [
                      for (var i = 0; i < items.take(6).length; i++)
                        Reveal(
                          delay: Duration(milliseconds: 70 * i),
                          child: DishCard(
                            width: w,
                            item: items[i],
                            onTap: () => showDishDetail(context, items[i]),
                            onAdd: () {
                              context.read<CartProvider>().add(items[i]);
                              showSnack(context, context.trRead('Added to cart'));
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 44),
              AppButton(
                label: context.tr('View Full Menu'),
                variant: AppButtonVariant.outline,
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () => context.go('/menu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// About preview
// ---------------------------------------------------------------------------

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 860;

    final imageBlock = Reveal(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 22),
            child: AspectRatio(
              aspectRatio: 4 / 4.6,
              child: AppImage(RestaurantInfo.storyImage),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: p.gold, width: 1.5),
                  top: BorderSide(color: p.gold, width: 1.5),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              color: p.gold,
              child: Column(
                children: [
                  Text('25+', style: AppType.serif(size: 30, weight: FontWeight.w700, color: BrandColors.black, height: 1)),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('Years of Excellence').toUpperCase(),
                    style: AppType.overline(size: 8.5, color: BrandColors.black),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          overline: context.tr('Our Story'),
          title: context.tr('The Art of French Dining'),
          subtitle: context.tr(
            'A Parisian institution in the heart of the city, where classic French technique meets contemporary artistry.',
          ),
          center: false,
        ),
        const SizedBox(height: 22),
        Text(
          context.tr(
            'Since 1998, Maison du Goût has welcomed guests into a world of candlelit elegance, seasonal produce and the quiet theatre of fine service. Every dish begins with a story: a farmer, a vineyard, a memory.',
          ),
          style: AppType.sans(size: 14, color: p.textMuted, height: 1.85),
        ),
        const SizedBox(height: 28),
        _StatRow(),
        const SizedBox(height: 32),
        AppButton(
          label: context.tr('Discover Our Story'),
          variant: AppButtonVariant.outline,
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => context.go('/story'),
        ),
      ],
    );

    return Container(
      color: p.isDark ? p.surface : const Color(0xFFF0E9DC),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: isMobile
              ? Column(
                  children: [imageBlock, const SizedBox(height: 48), textBlock],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: imageBlock),
                    const SizedBox(width: 64),
                    Expanded(flex: 6, child: Reveal(delay: const Duration(milliseconds: 120), child: textBlock)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stats = [
      ('25+', context.tr('Years of Excellence')),
      ('40+', context.tr('Signature Dishes')),
      ('600+', context.tr('Wine Labels')),
      ('4.9', context.tr('Guest Rating')),
    ];
    return Wrap(
      spacing: 36,
      runSpacing: 20,
      children: stats
          .map((s) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.$1, style: AppType.serif(size: 34, weight: FontWeight.w700, color: p.gold)),
                  const SizedBox(height: 2),
                  Text(s.$2, style: AppType.sans(size: 11.5, color: p.textMuted)),
                ],
              ))
          .toList(),
    );
  }
}

// ---------------------------------------------------------------------------
// Chef's special
// ---------------------------------------------------------------------------

class _ChefSpecialSection extends StatelessWidget {
  const _ChefSpecialSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 900;
    final menu = context.watch<MenuProvider>();
    final special = menu.byId('c1') ?? (menu.specials.isNotEmpty ? menu.specials.first : null);
    if (special == null) return const SizedBox.shrink();
    final french = context.isFrench;

    final images = Stack(
      children: [
        AspectRatio(
          aspectRatio: 1.1,
          child: AppImage(RestaurantInfo.chefSpecialImage),
        ),
        Positioned(
          left: 0,
          bottom: -28,
          child: Container(
            width: isMobile ? 120 : 180,
            height: isMobile ? 120 : 180,
            decoration: BoxDecoration(
              border: Border.all(color: BrandColors.black, width: 6),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: AppImage(RestaurantInfo.chefSpecialImage2),
          ),
        ),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr("Chef's Special").toUpperCase(),
          style: AppType.overline(color: p.gold),
        ),
        const SizedBox(height: 16),
        Text(
          special.displayName(french),
          style: AppType.serif(size: isMobile ? 32 : 44, color: BrandColors.cream, height: 1.15),
        ),
        const SizedBox(height: 18),
        Text(
          special.displayDescription(french),
          style: AppType.sans(size: 14.5, color: BrandColors.cream.withValues(alpha: 0.72), height: 1.85),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(formatEuro(special.price), style: AppType.serif(size: 34, weight: FontWeight.w700, color: p.gold)),
            const SizedBox(width: 14),
            Text(
              context.tr('per guest'),
              style: AppType.sans(size: 12, color: BrandColors.cream.withValues(alpha: 0.6)),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            AppButton(
              label: context.tr('Reserve Your Evening'),
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/reservations'),
            ),
            AppButton(
              label: context.tr('Add to Cart'),
              icon: Icons.shopping_bag_outlined,
              variant: AppButtonVariant.outlineLight,
              onPressed: () {
                context.read<CartProvider>().add(special);
                showSnack(context, context.trRead('Added to cart'));
              },
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: BrandColors.black,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF0B0B0C), const Color(0xFF1A1510)],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 64 : 100),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [images, const SizedBox(height: 60), content])
              : Row(
                  children: [
                    Expanded(flex: 5, child: Reveal(child: images)),
                    const SizedBox(width: 72),
                    Expanded(flex: 6, child: Reveal(delay: const Duration(milliseconds: 120), child: content)),
                  ],
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Testimonials
// ---------------------------------------------------------------------------

class _TestimonialsSection extends StatelessWidget {
  const _TestimonialsSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final french = context.isFrench;
    final isMobile = MediaQuery.of(context).size.width < 760;

    return Container(
      color: p.background,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            children: [
              Reveal(
                child: SectionHeading(
                  overline: context.tr('Guest Experiences'),
                  title: context.tr('Words From Our Guests'),
                ),
              ),
              const SizedBox(height: 44),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 900 ? 2 : 1;
                  const spacing = 24.0;
                  final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (var i = 0; i < SiteContent.testimonials.length; i++)
                        Reveal(
                          delay: Duration(milliseconds: 80 * i),
                          child: SizedBox(
                            width: w,
                            child: _TestimonialCard(data: SiteContent.testimonials[i], french: french),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool french;

  const _TestimonialCard({required this.data, required this.french});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.format_quote_rounded, size: 34, color: p.gold.withValues(alpha: 0.7)),
              const Spacer(),
              StarRating(rating: (data['rating'] as num).toDouble(), size: 15),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            (french ? data['quoteFr'] : data['quote']) as String,
            style: AppType.serif(size: 18, weight: FontWeight.w400, color: p.textPrimary, height: 1.6),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: p.goldSoft,
                child: Text(
                  (data['name'] as String).substring(0, 1),
                  style: AppType.serif(size: 16, color: p.gold),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] as String, style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary)),
                  Text(data['role'] as String, style: AppType.sans(size: 11.5, color: p.textMuted)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gallery preview
// ---------------------------------------------------------------------------

class _GalleryPreviewSection extends StatelessWidget {
  const _GalleryPreviewSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 760;
    final french = context.isFrench;
    final items = SiteContent.gallery.take(6).toList();

    Widget tile(GalleryItem item, double height) => _GalleryTile(item: item, height: height, french: french);

    return Container(
      color: p.isDark ? p.surface : const Color(0xFFF0E9DC),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            children: [
              Reveal(
                child: SectionHeading(
                  overline: context.tr('Gallery'),
                  title: context.tr('Atmosphere & Interior'),
                  subtitle: context.tr('Step inside our dining rooms, terrace and open kitchen.'),
                ),
              ),
              const SizedBox(height: 40),
              if (isMobile)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [for (final it in items) tile(it, 999)],
                )
              else
                SizedBox(
                  height: 420,
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: tile(items[0], 420)),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            Expanded(child: tile(items[1], 999)),
                            const SizedBox(height: 12),
                            Expanded(child: tile(items[2], 999)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            Expanded(child: tile(items[3], 999)),
                            const SizedBox(height: 12),
                            Expanded(child: tile(items[4], 999)),
                            const SizedBox(height: 12),
                            Expanded(child: tile(items[5], 999)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
              AppButton(
                label: context.tr('View Gallery'),
                variant: AppButtonVariant.outline,
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () => context.go('/gallery'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GalleryTile extends StatefulWidget {
  final GalleryItem item;
  final double height;
  final bool french;

  const _GalleryTile({required this.item, required this.height, required this.french});

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go('/gallery'),
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: _hovered ? 1.08 : 1,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                child: AppImage(widget.item.url),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: _hovered ? 0.75 : 0.45),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: AnimatedSlide(
                  offset: _hovered ? Offset.zero : const Offset(0, 0.15),
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    widget.french ? widget.item.captionFr : widget.item.caption,
                    style: AppType.serif(size: 15, color: BrandColors.cream),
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

// ---------------------------------------------------------------------------
// Offers
// ---------------------------------------------------------------------------

class _OffersSection extends StatelessWidget {
  const _OffersSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 760;

    final offers = [
      (
        context.tr('Seasonal Tasting Menu'),
        context.tr('Sundays & Mondays'),
        context.tr('Complimentary glass of champagne with every tasting menu.'),
        'https://images.unsplash.com/photo-1547595628-c61a29f496f0?auto=format&fit=crop&w=900&q=80',
        '/menu',
        context.tr('Explore Menu'),
      ),
      (
        context.tr('Chef\'s Table Experience'),
        'GOUT10',
        context.tr('A seven-course journey through the finest French terroir, crafted nightly by Chef Laurent Moreau.'),
        'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?auto=format&fit=crop&w=900&q=80',
        '/reservations',
        context.tr('Reserve'),
      ),
      (
        context.tr('Private Dining'),
        context.tr('For 8+ guests'),
        context.tr('Book for 8+ guests and enjoy a dedicated sommelier.'),
        'https://images.unsplash.com/photo-1559339352-11d035aa65de?auto=format&fit=crop&w=900&q=80',
        '/contact',
        context.tr('Contact Us'),
      ),
    ];

    return Container(
      color: p.background,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            children: [
              Reveal(
                child: SectionHeading(
                  overline: context.tr('Offers & Promotions'),
                  title: context.tr('Seasonal Indulgences'),
                ),
              ),
              const SizedBox(height: 44),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 980 ? 3 : (c.maxWidth >= 640 ? 2 : 1);
                  const spacing = 24.0;
                  final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (var i = 0; i < offers.length; i++)
                        Reveal(
                          delay: Duration(milliseconds: 80 * i),
                          child: SizedBox(
                            width: w,
                            child: _OfferCard(
                              title: offers[i].$1,
                              tag: offers[i].$2,
                              description: offers[i].$3,
                              image: offers[i].$4,
                              route: offers[i].$5,
                              cta: offers[i].$6,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final String title;
  final String tag;
  final String description;
  final String image;
  final String route;
  final String cta;

  const _OfferCard({
    required this.title,
    required this.tag,
    required this.description,
    required this.image,
    required this.route,
    required this.cta,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(aspectRatio: 16 / 10, child: AppImage(image)),
              Positioned(
                left: 16,
                top: 16,
                child: TagBadge(label: tag, color: p.gold, filled: true, icon: Icons.local_offer_outlined),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.serif(size: 23, color: p.textPrimary, height: 1.25)),
                const SizedBox(height: 10),
                Text(description, style: AppType.sans(size: 13, color: p.textMuted, height: 1.7)),
                const SizedBox(height: 20),
                AppButton(
                  label: cta,
                  variant: AppButtonVariant.outline,
                  height: 44,
                  fontSize: 11,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.go(route),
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
// Newsletter
// ---------------------------------------------------------------------------

class _NewsletterSection extends StatefulWidget {
  const _NewsletterSection();

  @override
  State<_NewsletterSection> createState() => _NewsletterSectionState();
}

class _NewsletterSectionState extends State<_NewsletterSection> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    final added = await context.read<AdminProvider>().subscribe(_controller.text);
    if (!mounted) return;
    setState(() => _sending = false);
    _controller.clear();
    showSnack(context, context.trRead(added ? 'Subscribed successfully. À bientôt!' : 'You are already subscribed.'));
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF151210), const Color(0xFF0B0B0C)],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: isMobile ? 56 : 84),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: isMobile
              ? Column(children: [_text(), const SizedBox(height: 28), _form()])
              : Row(
                  children: [
                    Expanded(child: _text()),
                    const SizedBox(width: 56),
                    Expanded(child: _form()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _text() {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Newsletter').toUpperCase(), style: AppType.overline(color: p.gold)),
        const SizedBox(height: 14),
        Text(context.tr('Join Our Newsletter'), style: AppType.serif(size: 34, color: BrandColors.cream)),
        const SizedBox(height: 12),
        Text(
          context.tr('Receive seasonal menus, private event invitations and exclusive offers.'),
          style: AppType.sans(size: 14, color: BrandColors.cream.withValues(alpha: 0.7), height: 1.75),
        ),
      ],
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _controller,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                      return context.trRead('Please enter a valid email');
                    }
                    return null;
                  },
                  style: AppType.sans(size: 14, color: BrandColors.cream),
                  decoration: InputDecoration(
                    hintText: context.tr('Your email address'),
                    hintStyle: AppType.sans(size: 13, color: BrandColors.cream.withValues(alpha: 0.45)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(2),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(2),
                      borderSide: const BorderSide(color: Color(0xFFC6A15B), width: 1.4),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(2),
                      borderSide: const BorderSide(color: Color(0xFFE06C75)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: context.tr('Subscribe'),
                loading: _sending,
                height: 52,
                fontSize: 11,
                horizontalPadding: 22,
                onPressed: _sending ? null : _subscribe,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Contact CTA
// ---------------------------------------------------------------------------

class _ContactCtaSection extends StatelessWidget {
  const _ContactCtaSection();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      color: p.background,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.wine_bar_outlined, size: 40, color: Color(0xFFC6A15B)),
            const SizedBox(height: 16),
            Text(
              context.tr('Reserve Your Evening'),
              textAlign: TextAlign.center,
              style: AppType.serif(size: 34, color: p.textPrimary),
            ),
            const SizedBox(height: 10),
            Text(
              RestaurantInfo.address,
              textAlign: TextAlign.center,
              style: AppType.sans(size: 13.5, color: p.textMuted),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 14,
              children: [
                AppButton(
                  label: context.tr('Book a Table'),
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.go('/reservations'),
                ),
                AppButton(
                  label: context.tr('Contact Us'),
                  variant: AppButtonVariant.outline,
                  onPressed: () => context.go('/contact'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
