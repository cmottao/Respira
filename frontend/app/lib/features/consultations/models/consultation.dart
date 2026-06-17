import 'message.dart';

/// Lifecycle of a consultation. A child may have at most one [ConsultationStatus.active]
/// consultation at a time; closing it stamps `closedAt` server-side.
enum ConsultationStatus {
  active,
  closed;

  static ConsultationStatus fromApi(String? s) {
    switch (s) {
      case 'CLOSED':
        return ConsultationStatus.closed;
      default:
        return ConsultationStatus.active;
    }
  }
}

/// AI-assessed risk for the child during the consultation. [unknown] covers a
/// freshly opened consultation that the AI has not yet evaluated (server sends
/// `null`). Colour mapping lives in the `RiskBadge` widget to keep this model
/// free of UI concerns.
enum RiskLevel {
  low,
  medium,
  high,
  unknown;

  /// Spanish label for display.
  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Riesgo bajo';
      case RiskLevel.medium:
        return 'Riesgo medio';
      case RiskLevel.high:
        return 'Riesgo alto';
      case RiskLevel.unknown:
        return 'Sin evaluar';
    }
  }

  static RiskLevel fromApi(String? s) {
    switch (s) {
      case 'LOW':
        return RiskLevel.low;
      case 'MEDIUM':
        return RiskLevel.medium;
      case 'HIGH':
        return RiskLevel.high;
      default:
        return RiskLevel.unknown;
    }
  }
}

/// A consultation: the unit that owns a chat history and the AI's evolving
/// assessment (risk level, symptoms, possible condition, recommendations) for
/// one child. Immutable — refetched from the server after each mutation.
class Consultation {
  final String id;
  final String childId;
  final String title;
  final ConsultationStatus status;
  final RiskLevel riskLevel;
  final String? possibleCondition;
  final List<String> symptoms;
  final List<String> recommendations;
  final DateTime startedAt;
  final DateTime? closedAt;
  final DateTime updatedAt;

  /// Child name carried by the API alongside the consultation so the list and
  /// chat header can label it without a second request.
  final String childFirstName;
  final String childLastName;

  final List<Message> messages;

  const Consultation({
    required this.id,
    required this.childId,
    required this.title,
    required this.status,
    required this.riskLevel,
    required this.possibleCondition,
    required this.symptoms,
    required this.recommendations,
    required this.startedAt,
    required this.closedAt,
    required this.updatedAt,
    required this.childFirstName,
    required this.childLastName,
    required this.messages,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    final child = json['child'];
    final childMap = child is Map ? child : const {};

    final rawMessages = json['messages'];
    final messages = rawMessages is List
        ? rawMessages
            .whereType<Map>()
            .map((m) => Message.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <Message>[];

    return Consultation(
      id: json['id'] as String,
      childId: json['childId'] as String? ?? childMap['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Consulta',
      status: ConsultationStatus.fromApi(json['status'] as String?),
      riskLevel: RiskLevel.fromApi(json['riskLevel'] as String?),
      possibleCondition: _nonEmpty(json['possibleCondition']),
      symptoms: _stringList(json['symptoms']),
      recommendations: _stringList(json['recommendations']),
      startedAt: _parseDate(json['startedAt']) ?? DateTime.now(),
      closedAt: _parseDate(json['closedAt']),
      updatedAt: _parseDate(json['updatedAt']) ??
          _parseDate(json['startedAt']) ??
          DateTime.now(),
      childFirstName: childMap['firstName'] as String? ?? '',
      childLastName: childMap['lastName'] as String? ?? '',
      messages: messages,
    );
  }

  bool get isActive => status == ConsultationStatus.active;
  bool get isClosed => status == ConsultationStatus.closed;

  String get childFullName => '$childFirstName $childLastName'.trim();

  bool get hasAssessment =>
      riskLevel != RiskLevel.unknown ||
      possibleCondition != null ||
      symptoms.isNotEmpty ||
      recommendations.isNotEmpty;

  /// Timestamp shown on cards as "last update".
  DateTime get lastUpdate => updatedAt;

  /// Returns a copy with [messages] replaced — used to append an optimistic
  /// bubble while the assistant reply is in flight.
  Consultation copyWithMessages(List<Message> messages) {
    return Consultation(
      id: id,
      childId: childId,
      title: title,
      status: status,
      riskLevel: riskLevel,
      possibleCondition: possibleCondition,
      symptoms: symptoms,
      recommendations: recommendations,
      startedAt: startedAt,
      closedAt: closedAt,
      updatedAt: updatedAt,
      childFirstName: childFirstName,
      childLastName: childLastName,
      messages: messages,
    );
  }

  /// Coerces the API's `Json` fields (which may be `null`, a list, or absent)
  /// into a clean `List<String>`, dropping blanks.
  static List<String> _stringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e?.toString().trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static String? _nonEmpty(dynamic raw) {
    if (raw is String && raw.trim().isNotEmpty) return raw.trim();
    return null;
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
