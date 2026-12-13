import 'package:material_ui/material_ui.dart';

enum SpendlyButtonVariant { primary, secondary }

/// Botão de ação do Spendly. Enquanto [loading] for verdadeiro fica desabilitado
/// e mostra um indicador, para evitar envio duplicado.
class SpendlyButton extends StatelessWidget {
  const SpendlyButton({
    required this.label,
    required this.onPressed,
    this.variant = SpendlyButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  });

  const SpendlyButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = SpendlyButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final SpendlyButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Ocupa toda a largura disponível; use só com largura limitada (fora de `Row`).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final onPressed = loading ? null : this.onPressed;
    final child = loading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);
    final icon = this.icon;

    final button = switch ((variant, icon)) {
      (SpendlyButtonVariant.primary, null) => FilledButton(
        onPressed: onPressed,
        child: child,
      ),
      (SpendlyButtonVariant.primary, final icon?) => FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: child,
      ),
      (SpendlyButtonVariant.secondary, null) => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      (SpendlyButtonVariant.secondary, final icon?) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: child,
      ),
    };
    final sized = expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
    if (!loading) {
      return sized;
    }
    return Semantics(
      container: true,
      button: true,
      enabled: false,
      label: '$label, carregando',
      excludeSemantics: true,
      child: sized,
    );
  }
}
