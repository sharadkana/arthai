import 'package:flutter/material.dart';

/// Interactive 3D-tilting tactile card with specular highlight border,
/// layered depth shadows, and gentle press/hover perspective.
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
    this.elevation = 1.0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final double elevation;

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
        (isDark ? const Color(0xFF151E3F) : Colors.white);
    final border = widget.borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: _hovered ? 0.22 : 0.10)
            : const Color(0xFFE2E8F0));

    final double rotX = _hovered ? -_pointerOffset.dy * 0.04 : 0.0;
    final double rotY = _hovered ? _pointerOffset.dx * 0.04 : 0.0;
    final double scale = _pressed ? 0.985 : (_hovered ? 1.01 : 1.0);

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(rotX)
      ..rotateY(rotY)
      ..scaleByDouble(scale, scale, 1.0, 1.0);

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
        onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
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
              // Ambient depth shadow
              BoxShadow(
                color: (isDark ? Colors.black : const Color(0xFF0A1128))
                    .withValues(alpha: (_hovered ? 0.16 : 0.08) * widget.elevation),
                blurRadius: _hovered ? 26 : 16,
                offset: Offset(0, _hovered ? 12 : 7),
              ),
              // Soft bottom lip for tactile 3D thickness
              BoxShadow(
                color: (isDark ? Colors.black : const Color(0xFF0A1128))
                    .withValues(alpha: 0.05 * widget.elevation),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// 3D Floating Pill Badge used for health scores & color-psychology status.
class HealthPill3D extends StatelessWidget {
  const HealthPill3D({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
