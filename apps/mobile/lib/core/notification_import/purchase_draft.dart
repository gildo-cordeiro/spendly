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
    this.paymentMethod,
    this.isIncome = false,
  });

  factory PurchaseDraft.fromJson(Map<String, Object?> json) {
    return PurchaseDraft(
      id: json['id']! as String,
      bank: Bank.values.byName(json['bank']! as String),
      description: json['description']! as String,
      amountCents: json['amountCents']! as int,
      date: DateTime.parse(json['date']! as String),
      cardLastDigits: json['cardLastDigits'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      isIncome: json['isIncome'] as bool? ?? false,
    );
  }

  final String id;
  final Bank bank;
  final String description;
  final int amountCents;
  final DateTime date;
  final String? cardLastDigits;
  final String? paymentMethod;
  final bool isIncome;

  Map<String, Object?> toJson() => {
    'id': id,
    'bank': bank.name,
    'description': description,
    'amountCents': amountCents,
    'date': date.toIso8601String(),
    'cardLastDigits': cardLastDigits,
    'paymentMethod': paymentMethod,
    'isIncome': isIncome,
  };

  @override
  List<Object?> get props => [
    id,
    bank,
    description,
    amountCents,
    date,
    cardLastDigits,
    paymentMethod,
    isIncome,
  ];
}
