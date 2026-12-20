import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import 'mascot_catalog.dart';
import 'mascot_image.dart';

/// Mascote do usuário (ou a dupla, no perfil Casal) numa pose de apoio, para
/// metas e telas vazias. Se a preferência não carregar, usa a Penny lilás.
class Companion extends StatefulWidget {
  const Companion({
    required this.pose,
    required this.couplePose,
    this.height = 120,
    super.key,
  });

  final String pose;
  final String couplePose;
  final double height;

  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion> {
  late final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  MascotPreference? _mascot;
  var _couple = false;
  var _loaded = false;
  var _request = 0;

  @override
  void initState() {
    super.initState();
    _repository = context.read<ExpenseRepository>();
    _changes = _repository.changes.listen((_) => _load());
    _load();
  }

  @override
  void dispose() {
    _changes.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final couple = _repository.profile == 'COUPLE';
    MascotPreference? mascot;
    if (!couple) {
      try {
        mascot = await _repository.mascot();
      } on ApiFailure {
        mascot = null;
      }
    }
    if (mounted && request == _request) {
      setState(() {
        _mascot = mascot;
        _couple = couple;
        _loaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return SizedBox(height: widget.height);
    if (_couple) {
      return MascotImage(
        asset: coupleAsset(widget.couplePose),
        semanticLabel: null,
        height: widget.height,
      );
    }
    return MascotImage(
      asset: mascotAsset(
        _mascot?.character ?? MascotPreferenceCharacterEnum.PENNY,
        _mascot?.color ?? defaultMascotColorHex,
        widget.pose,
      ),
      semanticLabel: null,
      height: widget.height,
    );
  }
}
