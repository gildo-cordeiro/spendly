import 'package:equatable/equatable.dart';

import 'bank.dart';

class PurchaseDraft extends Equatable {
  const PurchaseDraft({
    required this.id,
    required this.bank,
    required this.description,
    required this.amountCents,
    required this.date,
    this.cardLastDigits,
  });

  factory PurchaseDraft.fromJson(Map<String, Object?> json) {
    return PurchaseDraft(
      id: json['id']! as String,
      bank: Bank.values.byName(json['bank']! as String),
      description: json['description']! as String,
      amountCents: json['amountCents']! as int,
      date: DateTime.parse(json['date']! as String),
      cardLastDigits: json['cardLastDigits'] as String?,
    );
  }

  final String id;
  final Bank bank;
  final String description;
  final int amountCents;
  final DateTime date;
  final String? cardLastDigits;

  Map<String, Object?> toJson() => {
    'id': id,
    'bank': bank.name,
    'description': description,
    'amountCents': amountCents,
    'date': date.toIso8601String(),
    'cardLastDigits': cardLastDigits,
  };

  @override
  List<Object?> get props => [
    id,
    bank,
    description,
    amountCents,
    date,
    cardLastDigits,
  ];
}
