import 'package:material_ui/material_ui.dart';

class SpendlyLogo extends StatelessWidget {
  const SpendlyLogo({this.size = 72, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/brand/logo_s.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
