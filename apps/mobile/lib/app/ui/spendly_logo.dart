import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/spendly_palette.dart';

class SpendlyLogo extends StatelessWidget {
  const SpendlyLogo({this.size = 72, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _LogoPainter(
          tile: palette.primary,
          upper: palette.secondary,
          lower: palette.onPrimary,
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({
    required this.tile,
    required this.upper,
    required this.lower,
  });

  final Color tile;
  final Color upper;
  final Color lower;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 512;
    canvas
      ..save()
      ..scale(unit)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 512, 512),
          const Radius.circular(116),
        ),
        Paint()..color = tile,
      );

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawLine(
        const Offset(256, 62),
        const Offset(256, 108),
        stroke(lower, 30),
      )
      ..drawLine(
        const Offset(256, 404),
        const Offset(256, 450),
        stroke(lower, 30),
      )
      ..drawArc(
        Rect.fromCircle(center: const Offset(256, 186), radius: 70),
        0,
        -3 * pi / 2,
        false,
        stroke(upper, 46),
      )
      ..drawArc(
        Rect.fromCircle(center: const Offset(256, 326), radius: 70),
        -pi / 2,
        3 * pi / 2,
        false,
        stroke(lower, 46),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.tile != tile || old.upper != upper || old.lower != lower;
}
