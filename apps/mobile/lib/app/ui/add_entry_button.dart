import 'package:material_ui/material_ui.dart';

import '../theme/spendly_motion.dart';
import '../theme/spendly_spacing.dart';

/// Botão "+" único: ao tocar, vira as opções de lançar despesa ou receita.
class AddEntryButton extends StatefulWidget {
  const AddEntryButton({
    required this.onExpense,
    required this.onIncome,
    super.key,
  });

  final VoidCallback onExpense;
  final VoidCallback onIncome;

  @override
  State<AddEntryButton> createState() => _AddEntryButtonState();
}

class _AddEntryButtonState extends State<AddEntryButton> {
  var _open = false;

  void _toggle() => setState(() => _open = !_open);

  void _choose(VoidCallback action) {
    setState(() => _open = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SpendlyMotion.short;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSwitcher(
          duration: duration,
          switchInCurve: SpendlyMotion.curve,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: animation,
              alignment: Alignment.bottomRight,
              child: child,
            ),
          ),
          child: _open
              ? Column(
                  key: const ValueKey('options'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FloatingActionButton.extended(
                      heroTag: null,
                      onPressed: () => _choose(widget.onIncome),
                      icon: const Icon(Icons.south_west),
                      label: const Text('Receita'),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                    FloatingActionButton.extended(
                      heroTag: null,
                      onPressed: () => _choose(widget.onExpense),
                      icon: const Icon(Icons.north_east),
                      label: const Text('Despesa'),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                  ],
                )
              : const SizedBox.shrink(key: ValueKey('closed')),
        ),
        FloatingActionButton(
          heroTag: null,
          tooltip: _open ? 'Fechar' : 'Adicionar',
          onPressed: _toggle,
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: duration,
            curve: SpendlyMotion.curve,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
