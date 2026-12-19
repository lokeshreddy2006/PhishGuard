/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:phisguard_server/src/generated/scans/human_review_case.dart'
    as _ilsld69z;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'scans/evidence_item.dart' as _i5h4tg7r;
import 'scans/evidence_severity.dart' as _i3o3jnz3;
import 'scans/human_review_case.dart' as _iu8q4gay;
import 'scans/link_finding.dart' as _ih2utbmw;
import 'scans/reputation_status.dart' as _ioh1lfid;
import 'scans/review_access_exception.dart' as _inq44gdi;
import 'scans/review_decision.dart' as _i5ohzvlu;
import 'scans/review_status.dart' as _ii1n19xg;
import 'scans/scan_analysis_result.dart' as _i0fkaemo;
import 'scans/scan_channel.dart' as _iuor2f8e;
import 'scans/scan_request.dart' as _i4q97299;
import 'scans/scan_status.dart' as _ih5hxivm;
import 'scans/scan_validation_exception.dart' as _i2b22bl0;
import 'trends/channel_trend_bucket.dart' as _ikv0hxaj;
import 'trends/scam_trend_summary.dart' as _iwg48un6;
import 'voice/voice_transcription_result.dart' as _irp4kt6w;
export 'greetings/greeting.dart';
export 'scans/evidence_item.dart';
export 'scans/evidence_severity.dart';
export 'scans/human_review_case.dart';
export 'scans/link_finding.dart';
export 'scans/reputation_status.dart';
export 'scans/review_access_exception.dart';
export 'scans/review_decision.dart';
export 'scans/review_status.dart';
export 'scans/scan_analysis_result.dart';
export 'scans/scan_channel.dart';
export 'scans/scan_request.dart';
export 'scans/scan_status.dart';
export 'scans/scan_validation_exception.dart';
export 'trends/channel_trend_bucket.dart';
export 'trends/scam_trend_summary.dart';
export 'voice/voice_transcription_result.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_i5h4tg7r.EvidenceItem>,
          _is.getType<_i3o3jnz3.EvidenceSeverity>,
          _is.getType<_iu8q4gay.HumanReviewCase>,
          _is.getType<_ih2utbmw.LinkFinding>,
          _is.getType<_ioh1lfid.ReputationStatus>,
          _is.getType<_inq44gdi.ReviewAccessException>,
          _is.getType<_i5ohzvlu.ReviewDecision>,
          _is.getType<_ii1n19xg.ReviewStatus>,
          _is.getType<_i0fkaemo.ScanAnalysisResult>,
          _is.getType<_iuor2f8e.ScanChannel>,
          _is.getType<_i4q97299.ScanRequest>,
          _is.getType<_ih5hxivm.ScanStatus>,
          _is.getType<_i2b22bl0.ScanValidationException>,
          _is.getType<_ikv0hxaj.ChannelTrendBucket>,
          _is.getType<_iwg48un6.ScamTrendSummary>,
          _is.getType<_irp4kt6w.VoiceTranscriptionResult>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_i5h4tg7r.EvidenceItem?>,
          _is.getType<_i3o3jnz3.EvidenceSeverity?>,
          _is.getType<_iu8q4gay.HumanReviewCase?>,
          _is.getType<_ih2utbmw.LinkFinding?>,
          _is.getType<_ioh1lfid.ReputationStatus?>,
          _is.getType<_inq44gdi.ReviewAccessException?>,
          _is.getType<_i5ohzvlu.ReviewDecision?>,
          _is.getType<_ii1n19xg.ReviewStatus?>,
          _is.getType<_i0fkaemo.ScanAnalysisResult?>,
          _is.getType<_iuor2f8e.ScanChannel?>,
          _is.getType<_i4q97299.ScanRequest?>,
          _is.getType<_ih5hxivm.ScanStatus?>,
          _is.getType<_i2b22bl0.ScanValidationException?>,
          _is.getType<_ikv0hxaj.ChannelTrendBucket?>,
          _is.getType<_iwg48un6.ScamTrendSummary?>,
          _is.getType<_irp4kt6w.VoiceTranscriptionResult?>,
          _is.getType<List<_i5h4tg7r.EvidenceItem>>,
          _is.getType<List<_ih2utbmw.LinkFinding>>,
          _is.getType<List<_ikv0hxaj.ChannelTrendBucket>>,
          _is.getType<List<_ilsld69z.HumanReviewCase>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'EvidenceItem',
          'EvidenceSeverity',
          'HumanReviewCase',
          'LinkFinding',
          'ReputationStatus',
          'ReviewAccessException',
          'ReviewDecision',
          'ReviewStatus',
          'ScanAnalysisResult',
          'ScanChannel',
          'ScanRequest',
          'ScanStatus',
          'ScanValidationException',
          'ChannelTrendBucket',
          'ScamTrendSummary',
          'VoiceTranscriptionResult',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'human_review_case',
      dartName: 'HumanReviewCase',
      schema: 'public',
      module: 'phisguard',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'caseId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'channel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ScanChannel',
        ),
        _isp.ColumnDefinition(
          name: 'redactedExcerpt',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reasonForReview',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ReviewStatus',
        ),
        _isp.ColumnDefinition(
          name: 'reviewDecision',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ReviewDecision?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewerNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewerUserId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isSynthetic',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'reviewedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'human_review_case_id_unique',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'caseId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'human_review_case_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i5h4tg7r.EvidenceItem) {
      return _i5h4tg7r.EvidenceItem.fromJson(data) as T;
    }
    if (t == _i3o3jnz3.EvidenceSeverity) {
      return _i3o3jnz3.EvidenceSeverity.fromJson(data) as T;
    }
    if (t == _iu8q4gay.HumanReviewCase) {
      return _iu8q4gay.HumanReviewCase.fromJson(data) as T;
    }
    if (t == _ih2utbmw.LinkFinding) {
      return _ih2utbmw.LinkFinding.fromJson(data) as T;
    }
    if (t == _ioh1lfid.ReputationStatus) {
      return _ioh1lfid.ReputationStatus.fromJson(data) as T;
    }
    if (t == _inq44gdi.ReviewAccessException) {
      return _inq44gdi.ReviewAccessException.fromJson(data) as T;
    }
    if (t == _i5ohzvlu.ReviewDecision) {
      return _i5ohzvlu.ReviewDecision.fromJson(data) as T;
    }
    if (t == _ii1n19xg.ReviewStatus) {
      return _ii1n19xg.ReviewStatus.fromJson(data) as T;
    }
    if (t == _i0fkaemo.ScanAnalysisResult) {
      return _i0fkaemo.ScanAnalysisResult.fromJson(data) as T;
    }
    if (t == _iuor2f8e.ScanChannel) {
      return _iuor2f8e.ScanChannel.fromJson(data) as T;
    }
    if (t == _i4q97299.ScanRequest) {
      return _i4q97299.ScanRequest.fromJson(data) as T;
    }
    if (t == _ih5hxivm.ScanStatus) {
      return _ih5hxivm.ScanStatus.fromJson(data) as T;
    }
    if (t == _i2b22bl0.ScanValidationException) {
      return _i2b22bl0.ScanValidationException.fromJson(data) as T;
    }
    if (t == _ikv0hxaj.ChannelTrendBucket) {
      return _ikv0hxaj.ChannelTrendBucket.fromJson(data) as T;
    }
    if (t == _iwg48un6.ScamTrendSummary) {
      return _iwg48un6.ScamTrendSummary.fromJson(data) as T;
    }
    if (t == _irp4kt6w.VoiceTranscriptionResult) {
      return _irp4kt6w.VoiceTranscriptionResult.fromJson(data) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5h4tg7r.EvidenceItem?>()) {
      return (data != null ? _i5h4tg7r.EvidenceItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3o3jnz3.EvidenceSeverity?>()) {
      return (data != null ? _i3o3jnz3.EvidenceSeverity.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iu8q4gay.HumanReviewCase?>()) {
      return (data != null ? _iu8q4gay.HumanReviewCase.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ih2utbmw.LinkFinding?>()) {
      return (data != null ? _ih2utbmw.LinkFinding.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ioh1lfid.ReputationStatus?>()) {
      return (data != null ? _ioh1lfid.ReputationStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inq44gdi.ReviewAccessException?>()) {
      return (data != null
              ? _inq44gdi.ReviewAccessException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i5ohzvlu.ReviewDecision?>()) {
      return (data != null ? _i5ohzvlu.ReviewDecision.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ii1n19xg.ReviewStatus?>()) {
      return (data != null ? _ii1n19xg.ReviewStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0fkaemo.ScanAnalysisResult?>()) {
      return (data != null ? _i0fkaemo.ScanAnalysisResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iuor2f8e.ScanChannel?>()) {
      return (data != null ? _iuor2f8e.ScanChannel.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4q97299.ScanRequest?>()) {
      return (data != null ? _i4q97299.ScanRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih5hxivm.ScanStatus?>()) {
      return (data != null ? _ih5hxivm.ScanStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2b22bl0.ScanValidationException?>()) {
      return (data != null
              ? _i2b22bl0.ScanValidationException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ikv0hxaj.ChannelTrendBucket?>()) {
      return (data != null ? _ikv0hxaj.ChannelTrendBucket.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwg48un6.ScamTrendSummary?>()) {
      return (data != null ? _iwg48un6.ScamTrendSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irp4kt6w.VoiceTranscriptionResult?>()) {
      return (data != null
              ? _irp4kt6w.VoiceTranscriptionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == List<_i5h4tg7r.EvidenceItem>) {
      return (data as List)
              .map((e) => deserialize<_i5h4tg7r.EvidenceItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ih2utbmw.LinkFinding>) {
      return (data as List)
              .map((e) => deserialize<_ih2utbmw.LinkFinding>(e))
              .toList()
          as T;
    }
    if (t == List<_ikv0hxaj.ChannelTrendBucket>) {
      return (data as List)
              .map((e) => deserialize<_ikv0hxaj.ChannelTrendBucket>(e))
              .toList()
          as T;
    }
    if (t == List<_ilsld69z.HumanReviewCase>) {
      return (data as List)
              .map((e) => deserialize<_ilsld69z.HumanReviewCase>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _i5h4tg7r.EvidenceItem => 'EvidenceItem',
      _i3o3jnz3.EvidenceSeverity => 'EvidenceSeverity',
      _iu8q4gay.HumanReviewCase => 'HumanReviewCase',
      _ih2utbmw.LinkFinding => 'LinkFinding',
      _ioh1lfid.ReputationStatus => 'ReputationStatus',
      _inq44gdi.ReviewAccessException => 'ReviewAccessException',
      _i5ohzvlu.ReviewDecision => 'ReviewDecision',
      _ii1n19xg.ReviewStatus => 'ReviewStatus',
      _i0fkaemo.ScanAnalysisResult => 'ScanAnalysisResult',
      _iuor2f8e.ScanChannel => 'ScanChannel',
      _i4q97299.ScanRequest => 'ScanRequest',
      _ih5hxivm.ScanStatus => 'ScanStatus',
      _i2b22bl0.ScanValidationException => 'ScanValidationException',
      _ikv0hxaj.ChannelTrendBucket => 'ChannelTrendBucket',
      _iwg48un6.ScamTrendSummary => 'ScamTrendSummary',
      _irp4kt6w.VoiceTranscriptionResult => 'VoiceTranscriptionResult',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('phisguard.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i5h4tg7r.EvidenceItem():
        return 'EvidenceItem';
      case _i3o3jnz3.EvidenceSeverity():
        return 'EvidenceSeverity';
      case _iu8q4gay.HumanReviewCase():
        return 'HumanReviewCase';
      case _ih2utbmw.LinkFinding():
        return 'LinkFinding';
      case _ioh1lfid.ReputationStatus():
        return 'ReputationStatus';
      case _inq44gdi.ReviewAccessException():
        return 'ReviewAccessException';
      case _i5ohzvlu.ReviewDecision():
        return 'ReviewDecision';
      case _ii1n19xg.ReviewStatus():
        return 'ReviewStatus';
      case _i0fkaemo.ScanAnalysisResult():
        return 'ScanAnalysisResult';
      case _iuor2f8e.ScanChannel():
        return 'ScanChannel';
      case _i4q97299.ScanRequest():
        return 'ScanRequest';
      case _ih5hxivm.ScanStatus():
        return 'ScanStatus';
      case _i2b22bl0.ScanValidationException():
        return 'ScanValidationException';
      case _ikv0hxaj.ChannelTrendBucket():
        return 'ChannelTrendBucket';
      case _iwg48un6.ScamTrendSummary():
        return 'ScamTrendSummary';
      case _irp4kt6w.VoiceTranscriptionResult():
        return 'VoiceTranscriptionResult';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'EvidenceItem') {
      return deserialize<_i5h4tg7r.EvidenceItem>(data['data']);
    }
    if (dataClassName == 'EvidenceSeverity') {
      return deserialize<_i3o3jnz3.EvidenceSeverity>(data['data']);
    }
    if (dataClassName == 'HumanReviewCase') {
      return deserialize<_iu8q4gay.HumanReviewCase>(data['data']);
    }
    if (dataClassName == 'LinkFinding') {
      return deserialize<_ih2utbmw.LinkFinding>(data['data']);
    }
    if (dataClassName == 'ReputationStatus') {
      return deserialize<_ioh1lfid.ReputationStatus>(data['data']);
    }
    if (dataClassName == 'ReviewAccessException') {
      return deserialize<_inq44gdi.ReviewAccessException>(data['data']);
    }
    if (dataClassName == 'ReviewDecision') {
      return deserialize<_i5ohzvlu.ReviewDecision>(data['data']);
    }
    if (dataClassName == 'ReviewStatus') {
      return deserialize<_ii1n19xg.ReviewStatus>(data['data']);
    }
    if (dataClassName == 'ScanAnalysisResult') {
      return deserialize<_i0fkaemo.ScanAnalysisResult>(data['data']);
    }
    if (dataClassName == 'ScanChannel') {
      return deserialize<_iuor2f8e.ScanChannel>(data['data']);
    }
    if (dataClassName == 'ScanRequest') {
      return deserialize<_i4q97299.ScanRequest>(data['data']);
    }
    if (dataClassName == 'ScanStatus') {
      return deserialize<_ih5hxivm.ScanStatus>(data['data']);
    }
    if (dataClassName == 'ScanValidationException') {
      return deserialize<_i2b22bl0.ScanValidationException>(data['data']);
    }
    if (dataClassName == 'ChannelTrendBucket') {
      return deserialize<_ikv0hxaj.ChannelTrendBucket>(data['data']);
    }
    if (dataClassName == 'ScamTrendSummary') {
      return deserialize<_iwg48un6.ScamTrendSummary>(data['data']);
    }
    if (dataClassName == 'VoiceTranscriptionResult') {
      return deserialize<_irp4kt6w.VoiceTranscriptionResult>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('phisguard', this);
    _iacs.Protocol().registerHostProtocol('phisguard', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iu8q4gay.HumanReviewCase:
        return _iu8q4gay.HumanReviewCase.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'phisguard';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
