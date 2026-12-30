import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app/theme/arthai_theme.dart';

/// Glassmorphic 3D-tilting surface with layered shadows, subtle inner glow,
/// and responsive pointer/tap feedback.
class Depth3DCard extends StatefulWidget {
  const Depth3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 18,
    this.gradient,
    this.backgroundColor,
    this.borderColor,
    this.glowColor,
    this.elevation = 1.0,
    this.enableBlur = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? glowColor;
  final double elevation;
  final bool enableBlur;

  @override
  State<Depth3DCard> createState() => _Depth3DCardState();
}

class _Depth3DCardState extends State<Depth3DCard> {
  bool _hovered = false;
  bool _pressed = false;
  Offset _pointerOffset = Offset.zero;

  void _updateTilt(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final dx = ((localPosition.dx / size.width) - 0.5) * 2.0;
    final dy = ((localPosition.dy / size.height) - 0.5) * 2.0;
    setState(() {
      _pointerOffset = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = widget.backgroundColor ??
        (isDark
            ? ArthAIColors.charcoal.withValues(alpha: 0.88)
            : Colors.white.withValues(alpha: 0.94));
    final border = widget.borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: _hovered ? 0.24 : 0.13)
            : ArthAIColors.cardBorderLight);

    final double rotX = _hovered ? -_pointerOffset.dy * 0.035 : 0.0;
    final double rotY = _hovered ? _pointerOffset.dx * 0.035 : 0.0;
    final double scale = _pressed ? 0.985 : (_hovered ? 1.008 : 1.0);

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(rotX)
      ..rotateY(rotY)
      ..scaleByDouble(scale, scale, 1.0, 1.0);

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Material(
        type: MaterialType.transparency,
        child: widget.enableBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Padding(padding: widget.padding, child: widget.child),
              )
            : Padding(padding: widget.padding, child: widget.child),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) _updateTilt(e.localPosition, box.size);
      },
      onExit: (_) => setState(() {
        _hovered = false;
        _pointerOffset = Offset.zero;
      }),
      child: GestureDetector(
        onTapDown:
            widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
        onTapUp: widget.onTap != null
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          transform: transform,
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.gradient == null ? bg : null,
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: border, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : ArthAIColors.deepNavy)
                    .withValues(alpha: (_hovered ? 0.22 : 0.10) * widget.elevation),
                blurRadius: _hovered ? 26 : 16,
                offset: Offset(0, _hovered ? 12 : 7),
              ),
              if (widget.glowColor != null)
                BoxShadow(
                  color: widget.glowColor!.withValues(alpha: 0.22),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
            ],
          ),
          child: content,
        ),
      ),
    );
  }
}

/// 3D Floating Pill Badge for Financial Health & Status Indicators.
class HealthPill3D extends StatelessWidget {
  const HealthPill3D({
    super.key,
    required this.label,
    required this.subtitle,
    required this.color,
    this.icon,
    this.onTap,
  });

  final String label;
  final String subtitle;
  final Color color;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark
              ? color.withValues(alpha: 0.14)
              : color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.55), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.20),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 7),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : ArthAIColors.textSecondaryLight,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : color,
                  ),
                ),
              ],
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded,
                  size: 16, color: isDark ? Colors.white70 : color),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reusable Screen Backdrop applying Deep Navy / Light gradient consistently across all 30 screens.
class ArthAIBackdrop extends StatelessWidget {
  const ArthAIBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? ArthAIColors.darkScaffoldGradient
            : ArthAIColors.lightScaffoldGradient,
      ),
      child: child,
    );
  }
}

/// Reusable Screen Header for sub-pages with consistent spacing, icon badge, and action slot.
class ScreenPageHeader extends StatelessWidget {
  const ScreenPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.accentColor = ArthAIColors.gold,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color accentColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.25),
                        accentColor.withValues(alpha: 0.10),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: accentColor.withValues(alpha: 0.35)),
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark
                              ? ArthAIColors.textSecondaryDark
                              : ArthAIColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Custom-drawn 3D Wealth Illustration (Coins, Rupee Bag, Upward Arrow) for the Hero Card.
class WealthIllustration3D extends StatelessWidget {
  const WealthIllustration3D({super.key, this.size = 110});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.85,
      child: CustomPaint(painter: _Wealth3DPainter()),
    );
  }
}

class _Wealth3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Trend line glow
    final linePaint = Paint()
      ..color = ArthAIColors.emeraldGrowth.withValues(alpha: 0.85)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(w * 0.05, h * 0.55)
      ..lineTo(w * 0.32, h * 0.38)
      ..lineTo(w * 0.56, h * 0.45)
      ..lineTo(w * 0.90, h * 0.12);
    canvas.drawPath(path, linePaint);

    // Arrow head
    final arrowPaint = Paint()
      ..color = ArthAIColors.tealBright
      ..style = PaintingStyle.fill;
    final arrow = Path()
      ..moveTo(w * 0.95, h * 0.08)
      ..lineTo(w * 0.78, h * 0.11)
      ..lineTo(w * 0.89, h * 0.25)
      ..close();
    canvas.drawPath(arrow, arrowPaint);

    // Gold Coin Stacks
    void drawCoinStack(double cx, int count, double coinW) {
      for (int i = 0; i < count; i++) {
        final cy = h * 0.88 - i * (h * 0.085);
        final rect = Rect.fromCenter(
            center: Offset(cx, cy), width: coinW, height: h * 0.085);
        final rimPaint = Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFD97706), Color(0xFFFBBF24), Color(0xFFB45309)],
          ).createShader(rect);
        canvas.drawOval(rect, rimPaint);
        final topRect = Rect.fromCenter(
            center: Offset(cx, cy - h * 0.02),
            width: coinW,
            height: h * 0.065);
        canvas.drawOval(
            topRect, Paint()..color = const Color(0xFFFDE68A));
      }
    }

    drawCoinStack(w * 0.22, 3, w * 0.22);
    drawCoinStack(w * 0.44, 5, w * 0.22);

    // Gold Money Bag
    final bagCenter = Offset(w * 0.74, h * 0.66);
    final bagRect = Rect.fromCenter(
        center: bagCenter, width: w * 0.40, height: h * 0.46);
    final bagPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.3),
        colors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFB45309)],
      ).createShader(bagRect);
    canvas.drawOval(bagRect, bagPaint);

    // Bag neck
    final neckRect = Rect.fromCenter(
        center: Offset(w * 0.74, h * 0.41), width: w * 0.22, height: h * 0.12);
    canvas.drawRRect(
        RRect.fromRectAndRadius(neckRect, const Radius.circular(6)),
        Paint()..color = const Color(0xFFFBBF24));

    // Rupee symbol on bag
    final tp = TextPainter(
      text: const TextSpan(
        text: '₹',
        style: TextStyle(
          color: Color(0xFF78350F),
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(bagCenter.dx - tp.width / 2, bagCenter.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
