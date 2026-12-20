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
