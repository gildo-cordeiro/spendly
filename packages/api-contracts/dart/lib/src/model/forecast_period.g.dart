// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_period.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ForecastPeriodKindEnum _$forecastPeriodKindEnum_BEFORE_SALARY =
    const ForecastPeriodKindEnum._('BEFORE_SALARY');
const ForecastPeriodKindEnum _$forecastPeriodKindEnum_SALARY_DAY =
    const ForecastPeriodKindEnum._('SALARY_DAY');
const ForecastPeriodKindEnum _$forecastPeriodKindEnum_AFTER_SALARY =
    const ForecastPeriodKindEnum._('AFTER_SALARY');
const ForecastPeriodKindEnum _$forecastPeriodKindEnum_REST_OF_MONTH =
    const ForecastPeriodKindEnum._('REST_OF_MONTH');

ForecastPeriodKindEnum _$forecastPeriodKindEnumValueOf(String name) {
  switch (name) {
    case 'BEFORE_SALARY':
      return _$forecastPeriodKindEnum_BEFORE_SALARY;
    case 'SALARY_DAY':
      return _$forecastPeriodKindEnum_SALARY_DAY;
    case 'AFTER_SALARY':
      return _$forecastPeriodKindEnum_AFTER_SALARY;
    case 'REST_OF_MONTH':
      return _$forecastPeriodKindEnum_REST_OF_MONTH;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ForecastPeriodKindEnum> _$forecastPeriodKindEnumValues =
    BuiltSet<ForecastPeriodKindEnum>(const <ForecastPeriodKindEnum>[
  _$forecastPeriodKindEnum_BEFORE_SALARY,
  _$forecastPeriodKindEnum_SALARY_DAY,
  _$forecastPeriodKindEnum_AFTER_SALARY,
  _$forecastPeriodKindEnum_REST_OF_MONTH,
]);

Serializer<ForecastPeriodKindEnum> _$forecastPeriodKindEnumSerializer =
    _$ForecastPeriodKindEnumSerializer();

class _$ForecastPeriodKindEnumSerializer
    implements PrimitiveSerializer<ForecastPeriodKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BEFORE_SALARY': 'BEFORE_SALARY',
    'SALARY_DAY': 'SALARY_DAY',
    'AFTER_SALARY': 'AFTER_SALARY',
    'REST_OF_MONTH': 'REST_OF_MONTH',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BEFORE_SALARY': 'BEFORE_SALARY',
    'SALARY_DAY': 'SALARY_DAY',
    'AFTER_SALARY': 'AFTER_SALARY',
    'REST_OF_MONTH': 'REST_OF_MONTH',
  };

  @override
  final Iterable<Type> types = const <Type>[ForecastPeriodKindEnum];
  @override
  final String wireName = 'ForecastPeriodKindEnum';

  @override
  Object serialize(Serializers serializers, ForecastPeriodKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ForecastPeriodKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ForecastPeriodKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ForecastPeriod extends ForecastPeriod {
  @override
  final Date end;
  @override
  final ForecastPeriodKindEnum kind;
  @override
  final Date start;
  @override
  final int totalCents;

  factory _$ForecastPeriod([void Function(ForecastPeriodBuilder)? updates]) =>
      (ForecastPeriodBuilder()..update(updates))._build();

  _$ForecastPeriod._(
      {required this.end,
      required this.kind,
      required this.start,
      required this.totalCents})
      : super._();
  @override
  ForecastPeriod rebuild(void Function(ForecastPeriodBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ForecastPeriodBuilder toBuilder() => ForecastPeriodBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ForecastPeriod &&
        end == other.end &&
        kind == other.kind &&
        start == other.start &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ForecastPeriod')
          ..add('end', end)
          ..add('kind', kind)
          ..add('start', start)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class ForecastPeriodBuilder
    implements Builder<ForecastPeriod, ForecastPeriodBuilder> {
  _$ForecastPeriod? _$v;

  Date? _end;
  Date? get end => _$this._end;
  set end(Date? end) => _$this._end = end;

  ForecastPeriodKindEnum? _kind;
  ForecastPeriodKindEnum? get kind => _$this._kind;
  set kind(ForecastPeriodKindEnum? kind) => _$this._kind = kind;

  Date? _start;
  Date? get start => _$this._start;
  set start(Date? start) => _$this._start = start;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  ForecastPeriodBuilder() {
    ForecastPeriod._defaults(this);
  }

  ForecastPeriodBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _end = $v.end;
      _kind = $v.kind;
      _start = $v.start;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ForecastPeriod other) {
    _$v = other as _$ForecastPeriod;
  }

  @override
  void update(void Function(ForecastPeriodBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ForecastPeriod build() => _build();

  _$ForecastPeriod _build() {
    final _$result = _$v ??
        _$ForecastPeriod._(
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'ForecastPeriod', 'end'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ForecastPeriod', 'kind'),
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'ForecastPeriod', 'start'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'ForecastPeriod', 'totalCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
