import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import 'mascot_catalog.dart';
import 'mascot_image.dart';

class MascotPage extends StatefulWidget {
  const MascotPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const MascotPage()));
  }

  @override
  State<MascotPage> createState() => _MascotPageState();
}

class _MascotPageState extends State<MascotPage> {
  var _loading = true;
  MascotPreference? _saved;
  var _character = MascotPreferenceCharacterEnum.PENNY;
  var _color = defaultMascotColorHex;
  var _saving = false;
  var _loadFailed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _error = null;
    });
    try {
      final saved = await context.read<ExpenseRepository>().mascot();
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _character = saved?.character ?? _character;
        _color = saved?.color ?? _color;
        _loading = false;
      });
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadFailed = true;
          _error = failure.message;
        });
      }
    }
  }

  bool get _changed {
    final saved = _saved;
    return saved == null ||
        saved.character != _character ||
        mascotColorFolder(saved.color) != mascotColorFolder(_color);
  }

  Future<void> _save() async {
    final repository = context.read<ExpenseRepository>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await repository.setMascot(
        MascotPreferenceRequest(
          (b) => b
            ..character = MascotPreferenceRequestCharacterEnum.valueOf(
              _character.name,
            )
            ..color = _color,
        ),
      );
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Mascote salvo.')));
      Navigator.of(context).pop();
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = failure.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seu mascote')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.lg),
          children: [
            if (_loading)
              const LinearProgressIndicator(
                semanticsLabel: 'Carregando mascote',
              ),
            if (_error != null) ...[
              FormAlert(_error!),
              TextButton(
                onPressed: _loading ? null : _load,
                child: const Text('Tentar de novo'),
              ),
            ],
            Text(
              'Escolha quem acompanha as suas finanças e a cor da pelagem. '
              'O mascote muda de humor conforme o mês.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textSecondary),
            ),
            const SizedBox(height: SpendlySpacing.lg),
            for (final character in MascotPreferenceCharacterEnum.values)
              Padding(
                padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                child: _CharacterCard(
                  character: character,
                  colorHex: _color,
                  selected: _character == character,
                  onSelected: () => setState(() => _character = character),
                ),
              ),
            const SizedBox(height: SpendlySpacing.sm),
            Text('Cor', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: SpendlySpacing.sm),
            Wrap(
              spacing: SpendlySpacing.md,
              runSpacing: SpendlySpacing.md,
              children: [
                for (final option in mascotColors)
                  _ColorDot(
                    option: option,
                    selected:
                        mascotColorFolder(_color) ==
                        mascotColorFolder(option.hex),
                    onSelected: () => setState(() => _color = option.hex),
                  ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Salvar mascote',
              loading: _saving,
              expand: true,
              onPressed: _changed && !_loading && !_loadFailed ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.character,
    required this.colorHex,
    required this.selected,
    required this.onSelected,
  });

  final MascotPreferenceCharacterEnum character;
  final String colorHex;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = characterLabel(character);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$label. ${characterDescription(character)}',
      excludeSemantics: true,
      onTap: onSelected,
      child: SpendlyCard(
        onTap: onSelected,
        child: Row(
          children: [
            MascotImage(
              asset: mascotAsset(character, colorHex, 'feliz'),
              semanticLabel: null,
              height: 96,
              animated: selected,
            ),
            const SizedBox(width: SpendlySpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(label, style: textTheme.titleMedium),
                      if (selected) ...[
                        const SizedBox(width: SpendlySpacing.sm),
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: context.palette.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: SpendlySpacing.xs),
                  Text(
                    characterDescription(character),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final MascotColorOption option;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: option.label,
      excludeSemantics: true,
      onTap: onSelected,
      child: GestureDetector(
        onTap: onSelected,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: option.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? context.palette.textPrimary
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? Icon(Icons.check, color: context.palette.textPrimary)
              : null,
        ),
      ),
    );
  }
}
