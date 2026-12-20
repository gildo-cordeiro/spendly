// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contribution_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ContributionRequest extends ContributionRequest {
  @override
  final int amountCents;
  @override
  final Date date;

  factory _$ContributionRequest(
          [void Function(ContributionRequestBuilder)? updates]) =>
      (ContributionRequestBuilder()..update(updates))._build();

  _$ContributionRequest._({required this.amountCents, required this.date})
      : super._();
  @override
  ContributionRequest rebuild(
          void Function(ContributionRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ContributionRequestBuilder toBuilder() =>
      ContributionRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ContributionRequest &&
        amountCents == other.amountCents &&
        date == other.date;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ContributionRequest')
          ..add('amountCents', amountCents)
          ..add('date', date))
        .toString();
  }
}

class ContributionRequestBuilder
    implements Builder<ContributionRequest, ContributionRequestBuilder> {
  _$ContributionRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  ContributionRequestBuilder() {
    ContributionRequest._defaults(this);
  }

  ContributionRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _date = $v.date;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ContributionRequest other) {
    _$v = other as _$ContributionRequest;
  }

  @override
  void update(void Function(ContributionRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ContributionRequest build() => _build();

  _$ContributionRequest _build() {
    final _$result = _$v ??
        _$ContributionRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'ContributionRequest', 'amountCents'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ContributionRequest', 'date'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
