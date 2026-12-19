/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import '../scans/review_decision.dart' as _iinoo6ub;
import '../scans/review_status.dart' as _iwcjgq5r;
import '../scans/scan_channel.dart' as _ieg90w3i;

/// Minimal persisted record for cases escalated to human review.
/// Full raw message text and secrets are intentionally never stored.
abstract class HumanReviewCase
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  HumanReviewCase._({
    this.id,
    required this.caseId,
    required this.channel,
    required this.redactedExcerpt,
    required this.reasonForReview,
    required this.status,
    this.reviewDecision,
    this.reviewerNote,
    this.reviewerUserId,
    required this.isSynthetic,
    required this.createdAt,
    required this.updatedAt,
    this.reviewedAt,
  });

  factory HumanReviewCase({
    int? id,
    required String caseId,
    required _ieg90w3i.ScanChannel channel,
    required String redactedExcerpt,
    required String reasonForReview,
    required _iwcjgq5r.ReviewStatus status,
    _iinoo6ub.ReviewDecision? reviewDecision,
    String? reviewerNote,
    String? reviewerUserId,
    required bool isSynthetic,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? reviewedAt,
  }) = _HumanReviewCaseImpl;

  factory HumanReviewCase.fromJson(Map<String, dynamic> jsonSerialization) {
    return HumanReviewCase(
      id: jsonSerialization['id'] as int?,
      caseId: jsonSerialization['caseId'] as String,
      channel: _ieg90w3i.ScanChannel.fromJson(
        (jsonSerialization['channel'] as String),
      ),
      redactedExcerpt: jsonSerialization['redactedExcerpt'] as String,
      reasonForReview: jsonSerialization['reasonForReview'] as String,
      status: _iwcjgq5r.ReviewStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      reviewDecision: jsonSerialization['reviewDecision'] == null
          ? null
          : _iinoo6ub.ReviewDecision.fromJson(
              (jsonSerialization['reviewDecision'] as String),
            ),
      reviewerNote: jsonSerialization['reviewerNote'] as String?,
      reviewerUserId: jsonSerialization['reviewerUserId'] as String?,
      isSynthetic: _is.BoolJsonExtension.fromJson(
        jsonSerialization['isSynthetic'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['reviewedAt']),
    );
  }

  static final t = HumanReviewCaseTable();

  static const db = HumanReviewCaseRepository._();

  @override
  int? id;

  String caseId;

  _ieg90w3i.ScanChannel channel;

  String redactedExcerpt;

  String reasonForReview;

  _iwcjgq5r.ReviewStatus status;

  _iinoo6ub.ReviewDecision? reviewDecision;

  String? reviewerNote;

  String? reviewerUserId;

  bool isSynthetic;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? reviewedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [HumanReviewCase]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HumanReviewCase copyWith({
    int? id,
    String? caseId,
    _ieg90w3i.ScanChannel? channel,
    String? redactedExcerpt,
    String? reasonForReview,
    _iwcjgq5r.ReviewStatus? status,
    _iinoo6ub.ReviewDecision? reviewDecision,
    String? reviewerNote,
    String? reviewerUserId,
    bool? isSynthetic,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HumanReviewCase',
      if (id != null) 'id': id,
      'caseId': caseId,
      'channel': channel.toJson(),
      'redactedExcerpt': redactedExcerpt,
      'reasonForReview': reasonForReview,
      'status': status.toJson(),
      if (reviewDecision != null) 'reviewDecision': reviewDecision?.toJson(),
      if (reviewerNote != null) 'reviewerNote': reviewerNote,
      if (reviewerUserId != null) 'reviewerUserId': reviewerUserId,
      'isSynthetic': isSynthetic,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HumanReviewCase',
      if (id != null) 'id': id,
      'caseId': caseId,
      'channel': channel.toJson(),
      'redactedExcerpt': redactedExcerpt,
      'reasonForReview': reasonForReview,
      'status': status.toJson(),
      if (reviewDecision != null) 'reviewDecision': reviewDecision?.toJson(),
      if (reviewerNote != null) 'reviewerNote': reviewerNote,
      if (reviewerUserId != null) 'reviewerUserId': reviewerUserId,
      'isSynthetic': isSynthetic,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
    };
  }

  static HumanReviewCaseInclude include() {
    return HumanReviewCaseInclude._();
  }

  static HumanReviewCaseIncludeList includeList({
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    HumanReviewCaseInclude? include,
  }) {
    return HumanReviewCaseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HumanReviewCaseImpl extends HumanReviewCase {
  _HumanReviewCaseImpl({
    int? id,
    required String caseId,
    required _ieg90w3i.ScanChannel channel,
    required String redactedExcerpt,
    required String reasonForReview,
    required _iwcjgq5r.ReviewStatus status,
    _iinoo6ub.ReviewDecision? reviewDecision,
    String? reviewerNote,
    String? reviewerUserId,
    required bool isSynthetic,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? reviewedAt,
  }) : super._(
         id: id,
         caseId: caseId,
         channel: channel,
         redactedExcerpt: redactedExcerpt,
         reasonForReview: reasonForReview,
         status: status,
         reviewDecision: reviewDecision,
         reviewerNote: reviewerNote,
         reviewerUserId: reviewerUserId,
         isSynthetic: isSynthetic,
         createdAt: createdAt,
         updatedAt: updatedAt,
         reviewedAt: reviewedAt,
       );

  /// Returns a shallow copy of this [HumanReviewCase]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  HumanReviewCase copyWith({
    Object? id = _Undefined,
    String? caseId,
    _ieg90w3i.ScanChannel? channel,
    String? redactedExcerpt,
    String? reasonForReview,
    _iwcjgq5r.ReviewStatus? status,
    Object? reviewDecision = _Undefined,
    Object? reviewerNote = _Undefined,
    Object? reviewerUserId = _Undefined,
    bool? isSynthetic,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
  }) {
    return HumanReviewCase(
      id: id is int? ? id : this.id,
      caseId: caseId ?? this.caseId,
      channel: channel ?? this.channel,
      redactedExcerpt: redactedExcerpt ?? this.redactedExcerpt,
      reasonForReview: reasonForReview ?? this.reasonForReview,
      status: status ?? this.status,
      reviewDecision: reviewDecision is _iinoo6ub.ReviewDecision?
          ? reviewDecision
          : this.reviewDecision,
      reviewerNote: reviewerNote is String? ? reviewerNote : this.reviewerNote,
      reviewerUserId: reviewerUserId is String?
          ? reviewerUserId
          : this.reviewerUserId,
      isSynthetic: isSynthetic ?? this.isSynthetic,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reviewedAt: reviewedAt is _is.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
    );
  }
}

class HumanReviewCaseUpdateTable extends _is.UpdateTable<HumanReviewCaseTable> {
  HumanReviewCaseUpdateTable(super.table);

  _is.ColumnValue<String, String> caseId(String value) => _is.ColumnValue(
    table.caseId,
    value,
  );

  _is.ColumnValue<_ieg90w3i.ScanChannel, _ieg90w3i.ScanChannel> channel(
    _ieg90w3i.ScanChannel value,
  ) => _is.ColumnValue(
    table.channel,
    value,
  );

  _is.ColumnValue<String, String> redactedExcerpt(String value) =>
      _is.ColumnValue(
        table.redactedExcerpt,
        value,
      );

  _is.ColumnValue<String, String> reasonForReview(String value) =>
      _is.ColumnValue(
        table.reasonForReview,
        value,
      );

  _is.ColumnValue<_iwcjgq5r.ReviewStatus, _iwcjgq5r.ReviewStatus> status(
    _iwcjgq5r.ReviewStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_iinoo6ub.ReviewDecision, _iinoo6ub.ReviewDecision>
  reviewDecision(_iinoo6ub.ReviewDecision? value) => _is.ColumnValue(
    table.reviewDecision,
    value,
  );

  _is.ColumnValue<String, String> reviewerNote(String? value) =>
      _is.ColumnValue(
        table.reviewerNote,
        value,
      );

  _is.ColumnValue<String, String> reviewerUserId(String? value) =>
      _is.ColumnValue(
        table.reviewerUserId,
        value,
      );

  _is.ColumnValue<bool, bool> isSynthetic(bool value) => _is.ColumnValue(
    table.isSynthetic,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> reviewedAt(DateTime? value) =>
      _is.ColumnValue(
        table.reviewedAt,
        value,
      );
}

class HumanReviewCaseTable extends _is.Table<int?> {
  HumanReviewCaseTable({super.tableRelation})
    : super(tableName: 'human_review_case') {
    updateTable = HumanReviewCaseUpdateTable(this);
    caseId = _is.ColumnString(
      'caseId',
      this,
    );
    channel = _is.ColumnEnum(
      'channel',
      this,
      _is.EnumSerialization.byName,
    );
    redactedExcerpt = _is.ColumnString(
      'redactedExcerpt',
      this,
    );
    reasonForReview = _is.ColumnString(
      'reasonForReview',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    reviewDecision = _is.ColumnEnum(
      'reviewDecision',
      this,
      _is.EnumSerialization.byName,
    );
    reviewerNote = _is.ColumnString(
      'reviewerNote',
      this,
    );
    reviewerUserId = _is.ColumnString(
      'reviewerUserId',
      this,
    );
    isSynthetic = _is.ColumnBool(
      'isSynthetic',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
    reviewedAt = _is.ColumnDateTime(
      'reviewedAt',
      this,
    );
  }

  late final HumanReviewCaseUpdateTable updateTable;

  late final _is.ColumnString caseId;

  late final _is.ColumnEnum<_ieg90w3i.ScanChannel> channel;

  late final _is.ColumnString redactedExcerpt;

  late final _is.ColumnString reasonForReview;

  late final _is.ColumnEnum<_iwcjgq5r.ReviewStatus> status;

  late final _is.ColumnEnum<_iinoo6ub.ReviewDecision> reviewDecision;

  late final _is.ColumnString reviewerNote;

  late final _is.ColumnString reviewerUserId;

  late final _is.ColumnBool isSynthetic;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnDateTime reviewedAt;

  @override
  List<_is.Column> get columns => [
    id,
    caseId,
    channel,
    redactedExcerpt,
    reasonForReview,
    status,
    reviewDecision,
    reviewerNote,
    reviewerUserId,
    isSynthetic,
    createdAt,
    updatedAt,
    reviewedAt,
  ];
}

class HumanReviewCaseInclude extends _is.IncludeObject {
  HumanReviewCaseInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => HumanReviewCase.t;
}

class HumanReviewCaseIncludeList extends _is.IncludeList {
  HumanReviewCaseIncludeList._({
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HumanReviewCase.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => HumanReviewCase.t;
}

class HumanReviewCaseRepository {
  const HumanReviewCaseRepository._();

  /// Returns a list of [HumanReviewCase]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<HumanReviewCase>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HumanReviewCase>(
      where: where?.call(HumanReviewCase.t),
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HumanReviewCase]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `HumanReviewCase.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<HumanReviewCase>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HumanReviewCase>(
      where: where?.call(HumanReviewCase.t),
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HumanReviewCase] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<HumanReviewCase?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    int? offset,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HumanReviewCase>(
      where: where?.call(HumanReviewCase.t),
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HumanReviewCase] by its [id] or null if no such row exists.
  Future<HumanReviewCase?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HumanReviewCase>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HumanReviewCase]s in the list and returns the inserted rows.
  ///
  /// The returned [HumanReviewCase]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> insert(
    _is.DatabaseSession session,
    List<HumanReviewCase> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HumanReviewCase>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HumanReviewCase] and returns the inserted row.
  ///
  /// The returned [HumanReviewCase] will have its `id` field set.
  Future<HumanReviewCase> insertRow(
    _is.DatabaseSession session,
    HumanReviewCase row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<HumanReviewCase>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [HumanReviewCase]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [HumanReviewCase]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> upsert(
    _is.DatabaseSession session,
    List<HumanReviewCase> rows, {
    required _is.ColumnSelections<HumanReviewCaseTable> conflictColumns,
    _is.ColumnSelections<HumanReviewCaseTable>? updateColumns,
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HumanReviewCase>(
      rows,
      conflictColumns: conflictColumns(HumanReviewCase.t),
      updateColumns: updateColumns?.call(HumanReviewCase.t),
      updateWhere: updateWhere?.call(HumanReviewCase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HumanReviewCase] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [HumanReviewCase] will have its `id` field set.
  Future<HumanReviewCase?> upsertRow(
    _is.DatabaseSession session,
    HumanReviewCase row, {
    required _is.ColumnSelections<HumanReviewCaseTable> conflictColumns,
    _is.ColumnSelections<HumanReviewCaseTable>? updateColumns,
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HumanReviewCase>(
      row,
      conflictColumns: conflictColumns(HumanReviewCase.t),
      updateColumns: updateColumns?.call(HumanReviewCase.t),
      updateWhere: updateWhere?.call(HumanReviewCase.t),
      transaction: transaction,
    );
  }

  /// Updates all [HumanReviewCase]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> update(
    _is.DatabaseSession session,
    List<HumanReviewCase> rows, {
    _is.ColumnSelections<HumanReviewCaseTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HumanReviewCase>(
      rows,
      columns: columns?.call(HumanReviewCase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HumanReviewCase]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HumanReviewCase> updateRow(
    _is.DatabaseSession session,
    HumanReviewCase row, {
    _is.ColumnSelections<HumanReviewCaseTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<HumanReviewCase>(
      row,
      columns: columns?.call(HumanReviewCase.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HumanReviewCase] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HumanReviewCase?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<HumanReviewCaseUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<HumanReviewCase>(
      id,
      columnValues: columnValues(HumanReviewCase.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HumanReviewCase]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HumanReviewCaseUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<HumanReviewCaseTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HumanReviewCase>(
      columnValues: columnValues(HumanReviewCase.t.updateTable),
      where: where(HumanReviewCase.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HumanReviewCase]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> delete(
    _is.DatabaseSession session,
    List<HumanReviewCase> rows, {
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HumanReviewCase>(
      rows,
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HumanReviewCase].
  Future<HumanReviewCase> deleteRow(
    _is.DatabaseSession session,
    HumanReviewCase row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HumanReviewCase>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HumanReviewCase>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HumanReviewCaseTable> where,
    _is.OrderByBuilder<HumanReviewCaseTable>? orderBy,
    _is.OrderByListBuilder<HumanReviewCaseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HumanReviewCase>(
      where: where(HumanReviewCase.t),
      orderBy: orderBy?.call(HumanReviewCase.t),
      orderByList: orderByList?.call(HumanReviewCase.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HumanReviewCaseTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HumanReviewCase>(
      where: where?.call(HumanReviewCase.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HumanReviewCase] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HumanReviewCaseTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HumanReviewCase>(
      where: where(HumanReviewCase.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
