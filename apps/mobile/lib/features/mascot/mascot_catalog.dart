import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/theme/spendly_colors.dart';

class MascotColorOption {
  const MascotColorOption(this.hex, this.folder, this.label, this.color);

  final String hex;
  final String folder;
  final String label;
  final Color color;
}

const mascotColors = [
  MascotColorOption('#7058C8', 'purple', 'Roxo', SpendlyMascotColors.purple),
  MascotColorOption('#A99AE8', 'lilac', 'Lilás', SpendlyMascotColors.lilac),
  MascotColorOption('#5487CC', 'blue', 'Azul', SpendlyMascotColors.blue),
  MascotColorOption('#70C6A5', 'mint', 'Menta', SpendlyMascotColors.mint),
  MascotColorOption(
    '#F4C56E',
    'soft-yellow',
    'Amarelo suave',
    SpendlyMascotColors.softYellow,
  ),
  MascotColorOption('#EF858C', 'coral', 'Coral', SpendlyMascotColors.coral),
];

const defaultMascotColorHex = '#A99AE8';

String mascotColorFolder(String hex) {
  for (final option in mascotColors) {
    if (option.hex.toLowerCase() == hex.toLowerCase()) return option.folder;
  }
  return 'lilac';
}

String characterLabel(MascotPreferenceCharacterEnum character) =>
    character == MascotPreferenceCharacterEnum.MAX ? 'Max' : 'Penny';

String characterDescription(MascotPreferenceCharacterEnum character) =>
    character == MascotPreferenceCharacterEnum.MAX
    ? 'O gato creme com manchas azuis, calmo e brincalhão.'
    : 'A gata lilás, carinhosa e atenta.';

String mascotAsset(
  MascotPreferenceCharacterEnum character,
  String colorHex,
  String pose,
) =>
    'assets/mascots/${character.name.toLowerCase()}/'
    '${mascotColorFolder(colorHex)}/$pose.webp';

String coupleAsset(String pose) => 'assets/mascots/casal/$pose.webp';

String moodPose(MoodMoodEnum mood) => switch (mood) {
  MoodMoodEnum.VERY_HAPPY => 'comemorando',
  MoodMoodEnum.CALM => 'tranquilo',
  MoodMoodEnum.WORRIED => 'preocupado',
  _ => 'triste',
};

String couplePose(MoodMoodEnum mood) => switch (mood) {
  MoodMoodEnum.VERY_HAPPY => 'comemorando',
  MoodMoodEnum.CALM => 'tranquilo',
  _ => 'preocupado',
};

String moodLabel(MoodMoodEnum mood) => switch (mood) {
  MoodMoodEnum.VERY_HAPPY => 'Muito feliz',
  MoodMoodEnum.CALM => 'Tranquilo',
  MoodMoodEnum.WORRIED => 'Preocupado',
  _ => 'Tristinho',
};
