import 'package:material_ui/material_ui.dart';

/// Imagem do mascote com uma respiração leve, desligada quando o sistema pede
/// menos animação.
class MascotImage extends StatefulWidget {
  const MascotImage({
    required this.asset,
    required this.semanticLabel,
    this.height = 120,
    this.animated = true,
    super.key,
  });

  final String asset;
  final String? semanticLabel;
  final double height;
  final bool animated;

  @override
  State<MascotImage> createState() => _MascotImageState();
}

class _MascotImageState extends State<MascotImage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MascotImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final animate =
        widget.animated && !MediaQuery.of(context).disableAnimations;
    if (animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!animate && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.asset,
      height: widget.height,
      fit: BoxFit.contain,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.semanticLabel == null,
    );
    return AnimatedBuilder(
      animation: _controller,
      child: image,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -2 * t),
          child: Transform.scale(
            scale: 1 + 0.015 * t,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
      },
    );
  }
}
