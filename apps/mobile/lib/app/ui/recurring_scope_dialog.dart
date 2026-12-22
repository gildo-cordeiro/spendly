import 'package:material_ui/material_ui.dart';

enum RecurringChoice { onlyThis, thisAndFollowing }

Future<RecurringChoice?> askRecurringChoice(
  BuildContext context, {
  required String noun,
}) {
  return showDialog<RecurringChoice>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text('Editar $noun fixa'),
      children: [
        SimpleDialogOption(
          onPressed: () =>
              Navigator.of(dialogContext).pop(RecurringChoice.onlyThis),
          child: const Text('Só esta'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(RecurringChoice.thisAndFollowing),
          child: const Text('Esta e as seguintes'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}
