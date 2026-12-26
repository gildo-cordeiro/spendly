import 'package:spendly_api/spendly_api.dart';

String goalStatusLabel(Goal goal) {
  if (goal.archived) return 'Arquivada';
  return switch (goal.status) {
    GoalStatusEnum.IN_PROGRESS => 'Em andamento',
    GoalStatusEnum.ACHIEVED => 'Meta atingida',
    GoalStatusEnum.OVERDUE => 'Prazo vencido',
    _ => 'Em andamento',
  };
}

int goalPercent(Goal goal) => (goal.progressBasisPoints ~/ 100).clamp(0, 100);

/// 340 vira "3,4 meses"; só formata o valor calculado pela API.
String goalCoverageLabel(int hundredths) {
  final tenths = hundredths ~/ 10;
  return '${tenths ~/ 10},${tenths % 10} meses';
}

String contributionKindLabel(GoalContributionKindEnum kind) => switch (kind) {
  GoalContributionKindEnum.WITHDRAWAL => 'Retirada',
  GoalContributionKindEnum.YIELD => 'Rendimento',
  _ => 'Depósito',
};

String annualRateLabel(int basisPoints) {
  final cents = (basisPoints % 100).toString().padLeft(2, '0');
  return '${basisPoints ~/ 100},$cents% ao ano';
}

const _monthNames = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String monthNameLabel(int month) => _monthNames[month - 1];
