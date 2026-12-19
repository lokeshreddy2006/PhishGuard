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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../scans/review_decision.dart' as _iinoo6ub;
import '../scans/review_status.dart' as _iwcjgq5r;
import '../scans/scan_channel.dart' as _ieg90w3i;

/// Minimal persisted record for cases escalated to human review.
/// Full raw message text and secrets are intentionally never stored.
abstract class HumanReviewCase
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
      isSynthetic: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isSynthetic'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['reviewedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  /// Returns a shallow copy of this [HumanReviewCase]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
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
      reviewedAt: reviewedAt is _isc.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
    );
  }
}
