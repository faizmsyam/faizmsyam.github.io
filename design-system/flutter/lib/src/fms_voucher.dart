import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Coupon whose right stub tears off when it is used.
class FmsVoucher extends StatefulWidget {
  const FmsVoucher({
    super.key,
    required this.title,
    required this.subtitle,
    this.caption,
    this.used = false,
    this.onChanged,
    this.radius = 14,
  });

  final String title;
  final String subtitle;
  final String? caption;
  final bool used;
  final ValueChanged<bool>? onChanged;
  final double radius;

  @override
  State<FmsVoucher> createState() => _FmsVoucherState();
}

class _FmsVoucherState extends State<FmsVoucher> {
  static const Curve _spring = Cubic(0.34, 1.55, 0.64, 1);
  static const Duration _time = Duration(milliseconds: 450);
  static const Color _success = Color(0xFF16794A);

  late bool _used = widget.used;

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() => _used = !_used);
    widget.onChanged?.call(_used);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String? caption = widget.caption;
    final double radius = widget.radius * 1.2;

    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(132),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipPath(
              clipper: _TicketClipper(radius: radius, notchOnRight: true),
              child: Container(
                color: c.primary,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: 31,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                        ),
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.onPrimary, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            toggled: _used,
            label: _used ? 'Kupon terpakai' : 'Pakai kupon',
            excludeSemantics: true,
            onTap: _toggle,
            child: GestureDetector(
              onTap: _toggle,
              child: AnimatedSlide(
                offset: _used ? const Offset(0.09, 0.05) : Offset.zero,
                duration: _time,
                curve: _spring,
                child: AnimatedRotation(
                  turns: _used ? 0.025 : 0,
                  alignment: Alignment.bottomLeft,
                  duration: _time,
                  curve: _spring,
                  child: ClipPath(
                    clipper: _TicketClipper(
                      radius: radius,
                      notchOnRight: false,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 104,
                      color: _used ? _success : c.primary,
                      alignment: Alignment.center,
                      child: CustomPaint(
                        painter: _DashPainter(
                          c.onPrimary.withValues(alpha: _used ? 0 : 0.55),
                        ),
                        child: Center(
                          child: Text(
                            _used ? 'Terpakai' : 'Pakai',
                            style: TextStyle(
                              color: _used ? Colors.white : c.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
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

/// One half of the ticket: rounded outside, two bites on the torn side.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.radius, required this.notchOnRight});

  final double radius;
  final bool notchOnRight;

  @override
  Path getClip(Size size) {
    final Radius corner = Radius.circular(radius);
    final double x = notchOnRight ? size.width : 0;
    final Path card = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: notchOnRight ? corner : Radius.zero,
          bottomLeft: notchOnRight ? corner : Radius.zero,
          topRight: notchOnRight ? Radius.zero : corner,
          bottomRight: notchOnRight ? Radius.zero : corner,
        ),
      );
    final Path bites = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 13))
      ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: 13));
    return Path.combine(PathOperation.difference, card, bites);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.radius != radius;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (double y = 20; y < size.height - 16; y += 12) {
      canvas.drawLine(Offset(1.5, y), Offset(1.5, y + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
