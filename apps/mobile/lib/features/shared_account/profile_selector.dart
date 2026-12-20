import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import 'profile_cubit.dart';

class ProfileSelector extends StatelessWidget {
  const ProfileSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.xs,
        SpendlySpacing.lg,
        SpendlySpacing.sm,
      ),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
          ),
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.person_outline),
              label: Text('Pessoal'),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.favorite_border),
              label: Text('Casal'),
            ),
          ],
          selected: {state.coupleSelected},
          onSelectionChanged: (selection) =>
              context.read<ProfileCubit>().select(couple: selection.single),
        ),
      ),
    );
  }
}
