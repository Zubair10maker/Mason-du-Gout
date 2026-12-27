import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// Brand mark
// ---------------------------------------------------------------------------

/// Monogram + wordmark for Maison du Goût.
class BrandLogo extends StatelessWidget {
  final bool onDark;
  final bool compact;
  final double fontSize;

  const BrandLogo({super.key, this.onDark = false, this.compact = false, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textColor = onDark ? p.cream : p.textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: fontSize * 1.75,
          height: fontSize * 1.75,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: p.gold, width: 1.2),
          ),
          alignment: Alignment.center,
          child: Text(
            'M',
            style: AppType.serif(size: fontSize * 1.05, weight: FontWeight.w700, color: p.gold, height: 1),
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MAISON DU GOÛT',
                style: AppType.serif(
                  size: fontSize * 0.82,
                  weight: FontWeight.w600,
                  color: textColor,
                  letterSpacing: 2.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'PARIS · EST. 1998',
                style: AppType.overline(size: fontSize * 0.32, color: onDark ? p.cream.withValues(alpha: 0.65) : p.textMuted),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum AppButtonVariant { gold, outline, outlineLight, dark, ghost }

/// Main call-to-action button with hover animation and loading state.
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool expand;
  final AppButtonVariant variant;
  final double height;
  final double fontSize;
  final double horizontalPadding;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = false,
    this.variant = AppButtonVariant.gold,
    this.height = 52,
    this.fontSize = 12.5,
    this.horizontalPadding = 28,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = widget.onPressed != null && !widget.loading;

    late Color bg;
    late Color fg;
    Border? border;
    Color? glow;

    switch (widget.variant) {
      case AppButtonVariant.gold:
        bg = _hovered ? const Color(0xFFD8B672) : p.gold;
        fg = BrandColors.black;
        glow = p.gold.withValues(alpha: _hovered ? 0.4 : 0.18);
        break;
      case AppButtonVariant.outline:
        bg = _hovered ? p.gold.withValues(alpha: 0.1) : Colors.transparent;
        fg = _hovered ? p.gold : p.textPrimary;
        border = Border.all(color: _hovered ? p.gold : p.gold.withValues(alpha: 0.6), width: 1.1);
        break;
      case AppButtonVariant.outlineLight:
        bg = _hovered ? Colors.white.withValues(alpha: 0.12) : Colors.transparent;
        fg = _hovered ? p.gold : p.cream;
        border = Border.all(color: _hovered ? p.gold : Colors.white.withValues(alpha: 0.55), width: 1.1);
        break;
      case AppButtonVariant.dark:
        bg = _hovered ? const Color(0xFF232326) : BrandColors.black;
        fg = p.cream;
        break;
      case AppButtonVariant.ghost:
        bg = _hovered ? p.gold.withValues(alpha: 0.1) : Colors.transparent;
        fg = _hovered ? p.gold : p.textMuted;
        break;
    }

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading)
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (widget.icon != null)
          Icon(widget.icon, size: 16, color: fg),
        if (widget.loading || widget.icon != null) const SizedBox(width: 9),
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.sans(
              size: widget.fontSize,
              weight: FontWeight.w600,
              color: fg,
              letterSpacing: 1.8,
              height: 1.2,
            ),
          ),
        ),
        if (widget.variant != AppButtonVariant.ghost && widget.trailingIcon != null) ...[
          const SizedBox(width: 9),
          AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            offset: _hovered ? const Offset(0.25, 0) : Offset.zero,
            child: Icon(widget.trailingIcon, size: 16, color: fg),
          ),
        ],
      ],
    );

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: widget.expand ? double.infinity : null,
          height: widget.height,
          padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
          transform: Matrix4.translationValues(0, _hovered && enabled ? -1.5 : 0, 0),
          decoration: BoxDecoration(
            color: bg,
            border: border,
            borderRadius: BorderRadius.circular(2),
            boxShadow: glow == null
                ? null
                : [BoxShadow(color: glow, blurRadius: 22, offset: const Offset(0, 8))],
          ),
          child: Opacity(opacity: enabled || widget.loading ? 1 : 0.45, child: content),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Text field
// ---------------------------------------------------------------------------

/// Labelled form field with validation and optional password toggle.
class AppTextField extends StatefulWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? initialValue;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final IconData? icon;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;

  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.initialValue,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.icon,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.onChanged,
    this.onFieldSubmitted,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.controller == null ? widget.initialValue : null,
      validator: widget.validator,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: AppType.sans(size: 14, color: context.palette.textPrimary),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        counterText: '',
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, size: 18, color: context.palette.textMuted),
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _hidden ? 'Show password' : 'Hide password',
                icon: Icon(
                  _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 18,
                  color: context.palette.textMuted,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Images
// ---------------------------------------------------------------------------

/// Network image with fade-in, loading skeleton and graceful error state.
class AppImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  const AppImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fallback = Container(
      width: width,
      height: height,
      color: p.goldSoft,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant_menu_rounded, color: p.gold, size: 28),
    );
    if (url.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 350),
      placeholder: (context, _) => Container(
        width: width,
        height: height,
        color: p.goldSoft.withValues(alpha: 0.6),
      ),
      errorWidget: (context, _, __) => fallback,
    );
  }
}

// ---------------------------------------------------------------------------
// Section heading
// ---------------------------------------------------------------------------

/// Elegant section title with gold overline and optional subtitle.
class SectionHeading extends StatelessWidget {
  final String? overline;
  final String title;
  final String? subtitle;
  final bool center;
  final bool onDark;
  final double titleSize;
  final double maxWidth;

  const SectionHeading({
    super.key,
    this.overline,
    required this.title,
    this.subtitle,
    this.center = true,
    this.onDark = false,
    this.titleSize = 38,
    this.maxWidth = 620,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        if (overline != null) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 28, height: 1, color: p.gold),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  overline!.toUpperCase(),
                  style: AppType.overline(
                    color: p.gold,
                    size: 11,
                  ),
                ),
              ),
              if (center) ...[
                const SizedBox(width: 12),
                Container(width: 28, height: 1, color: p.gold),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Text(
            title,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: AppType.serif(
              size: titleSize,
              color: onDark ? p.cream : p.textPrimary,
              height: 1.15,
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              subtitle!,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: AppType.sans(
                size: 14.5,
                color: onDark ? p.cream.withValues(alpha: 0.72) : p.textMuted,
                height: 1.75,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Scroll reveal
// ---------------------------------------------------------------------------

/// Fades and slides its child into view the first time it becomes visible.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double offsetY;

  const Reveal({super.key, required this.child, this.delay = Duration.zero, this.offsetY = 28});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _visible = false;
  final Key _key = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (!_visible && info.visibleFraction > 0.02) {
          Future.delayed(widget.delay, () {
            if (mounted) setState(() => _visible = true);
          });
        }
      },
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        child: AnimatedSlide(
          offset: _visible ? Offset.zero : Offset(0, widget.offsetY / 200),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Badges & ratings
// ---------------------------------------------------------------------------

class TagBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  const TagBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: filled ? BrandColors.black : color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppType.sans(
              size: 10,
              weight: FontWeight.w600,
              color: filled ? BrandColors.black : color,
              letterSpacing: 0.4,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final Color? color;
  final Color? emptyColor;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 14,
    this.color,
    this.emptyColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = color ?? p.gold;
    final inactive = emptyColor ?? p.border;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData icon;
        if (rating >= i + 0.75) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.25) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: rating >= i + 0.25 ? active : inactive);
      }),
    );
  }
}

/// Tappable 1–5 star selector for writing a review.
class RatingInput extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  const RatingInput({super.key, required this.value, required this.onChanged, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final selected = i < value;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onChanged(i + 1),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                selected ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: selected ? p.gold : p.border,
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Quantity stepper
// ---------------------------------------------------------------------------

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final double size;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget button(IconData icon, VoidCallback onTap, String tip) {
      return Tooltip(
        message: tip,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: 15, color: p.textPrimary),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove_rounded, onDecrement, 'Decrease'),
          SizedBox(
            width: size * 0.7,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary),
            ),
          ),
          button(Icons.add_rounded, onIncrement, 'Increase'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty / error states
// ---------------------------------------------------------------------------

class StateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  const StateView({
    super.key,
    this.icon = Icons.restaurant_menu_rounded,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: compact ? 24 : 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.goldSoft.withValues(alpha: 0.7),
                border: Border.all(color: p.gold.withValues(alpha: 0.4)),
              ),
              child: Icon(icon, color: p.gold, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppType.serif(size: 24, color: p.textPrimary),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppType.sans(size: 14, color: p.textMuted, height: 1.7),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              AppButton(label: actionLabel!, onPressed: onAction, height: 46),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact inline error banner.
class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFB3261E).withValues(alpha: 0.08),
        border: Border.all(color: const Color(0xFFB3261E).withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 17, color: Color(0xFFB3261E)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppType.sans(size: 12.5, color: const Color(0xFFB3261E), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page banner for inner pages
// ---------------------------------------------------------------------------

/// Dark hero banner used at the top of inner pages.
class PageBanner extends StatelessWidget {
  final String overline;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final double height;

  const PageBanner({
    super.key,
    required this.overline,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.height = 380,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isMobile = MediaQuery.of(context).size.width < 700;
    return SizedBox(
      height: isMobile ? height * 0.82 : height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(imageUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0xCC0B0B0C), Color(0xFF0B0B0C)],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(isMobile ? 24 : 64, 0, isMobile ? 24 : 64, isMobile ? 40 : 56),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(overline.toUpperCase(), style: AppType.overline(color: p.gold), textAlign: TextAlign.center),
                      const SizedBox(height: 14),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppType.serif(
                          size: isMobile ? 34 : 54,
                          weight: FontWeight.w600,
                          color: BrandColors.cream,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: AppType.sans(size: 14, color: BrandColors.cream.withValues(alpha: 0.75), height: 1.7),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a floating confirmation or error message.
void showSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}
