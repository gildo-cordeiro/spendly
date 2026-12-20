import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import 'mascot_catalog.dart';
import 'mascot_image.dart';
import 'mood_cubit.dart';

/// Humor financeiro do mês com o mascote na pose correspondente. Se o humor
/// não carregar, o cartão simplesmente não aparece: ele não é essencial.
class MoodCard extends StatelessWidget {
  const MoodCard({required this.month, super.key});

  final ReferenceMonth month;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(month),
      create: (context) =>
          MoodCubit(context.read<ExpenseRepository>(), month)..load(),
      child: const _MoodView(),
    );
  }
}

class _MoodView extends StatelessWidget {
  const _MoodView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoodCubit>().state;
    final mood = state.mood;
    if (mood == null) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    final shown = state.couple && mood.mood == MoodMoodEnum.SAD
        ? MoodMoodEnum.WORRIED
        : mood.mood;
    final label = moodLabel(shown);
    final String asset;
    final String semanticLabel;
    if (state.couple) {
      final couple = couplePose(mood.mood);
      asset = coupleAsset(couple);
      semanticLabel = 'Penny e Max, humor ${label.toLowerCase()}';
    } else {
      final mascot = state.mascot;
      asset = mascotAsset(
        mascot?.character ?? MascotPreferenceCharacterEnum.PENNY,
        mascot?.color ?? defaultMascotColorHex,
        moodPose(mood.mood),
      );
      semanticLabel = 'Seu mascote, humor ${label.toLowerCase()}';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.lg),
      child: SpendlyCard(
        title: state.couple ? 'Humor do casal' : 'Humor do mês',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MascotImage(asset: asset, semanticLabel: semanticLabel),
            const SizedBox(width: SpendlySpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mood.message, style: textTheme.titleMedium),
                  const SizedBox(height: SpendlySpacing.xs),
                  Text(label, style: textTheme.bodySmall),
                  const SizedBox(height: SpendlySpacing.sm),
                  for (final reason in mood.reasons)
                    Text(reason.message, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
