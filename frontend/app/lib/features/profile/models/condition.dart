/// A selectable pre-existing respiratory condition from the server catalogue.
///
/// Identified by [id] (a UUID) — the value used as `condition_ids` when
/// creating/updating children. [name] is the display label.
class Condition {
  final String id;
  final String name;
  final String description;

  const Condition({
    required this.id,
    required this.name,
    this.description = '',
  });

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      id: json['id'] as String,
      name: json['name'] as String,
      // Documented as required, but tolerate absent/null rather than throw.
      description: (json['description'] as String?) ?? '',
    );
  }
}
