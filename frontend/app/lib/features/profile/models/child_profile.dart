enum Gender {
  male,
  female;

  String get label {
    switch (this) {
      case Gender.male:
        return 'Masculino';
      case Gender.female:
        return 'Femenino';
    }
  }

  /// Value sent to / received from the API.
  String get apiValue => name;

  /// Maps the API's "male"/"female" string. Defaults to [Gender.female] for
  /// any unknown/absent value rather than throwing.
  static Gender fromApi(String? s) {
    switch (s) {
      case 'male':
        return Gender.male;
      default:
        return Gender.female;
    }
  }
}

const List<String> _monthAbbr = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

class ChildProfile {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime birthDate;
  final Gender gender;
  final double weightKg;
  final double heightCm;
  final String status;
  final Set<String> conditions;

  const ChildProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.gender,
    required this.weightKg,
    required this.heightCm,
    this.status = 'active',
    required this.conditions,
  });

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      gender: Gender.fromApi(json['gender'] as String?),
      weightKg: (json['weight'] as num).toDouble(),
      heightCm: (json['height'] as num).toDouble(),
      status: (json['status'] as String?) ?? 'active',
      conditions: _conditionIds(json['conditions']),
    );
  }

  /// Flattens the API's junction rows — shaped
  /// `{ childId, conditionId, condition: { id, name, description } }` — to a
  /// set of condition ids. Prefers the nested `condition.id`, falling back to
  /// the flat `conditionId`.
  static Set<String> _conditionIds(dynamic raw) {
    if (raw is! List) return <String>{};
    final ids = <String>{};
    for (final row in raw) {
      if (row is! Map) continue;
      final nested = row['condition'];
      final id = (nested is Map ? nested['id'] : null) ?? row['conditionId'];
      if (id is String) ids.add(id);
    }
    return ids;
  }

  /// PATCH body — only the editable fields, in snake_case. `birth_date` is a
  /// zero-padded `YYYY-MM-DD` (not a full ISO datetime). `condition_ids` fully
  /// replaces the child's linked conditions (`[]` clears all).
  Map<String, dynamic> toPatchJson() {
    return {
      'birth_date': _formatBirthDate(birthDate),
      'weight': weightKg,
      'height': heightCm,
      'gender': gender.apiValue,
      'condition_ids': conditions.toList(),
    };
  }

  String get fullName => '$firstName $lastName';

  /// First two words of [fullName] — used as the tab label (e.g. "Valeria Gómez").
  String get shortName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.take(2).join(' ');
  }

  /// "18 mar 2023"
  String get birthDateLabel => birthDateLabelFor(birthDate);

  /// "18 mar 2023" for any date — usable before a [ChildProfile] exists (e.g.
  /// the add-child form's date field).
  static String birthDateLabelFor(DateTime date) =>
      '${date.day} ${_monthAbbr[date.month - 1]} ${date.year}';

  /// "3 años · 2 meses" computed from [birthDate] to today.
  String get ageLabel {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    if (months < 0) {
      years--;
      months += 12;
    }
    return '$years años · $months meses';
  }

  static String _formatBirthDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  ChildProfile copyWith({
    DateTime? birthDate,
    Gender? gender,
    double? weightKg,
    double? heightCm,
    String? status,
    Set<String>? conditions,
  }) {
    return ChildProfile(
      id: id,
      firstName: firstName,
      lastName: lastName,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      status: status ?? this.status,
      conditions: conditions ?? this.conditions,
    );
  }
}

/// The payload for creating a brand-new child via `POST /children`. Unlike
/// [ChildProfile] it has no server-assigned `id` and carries the name fields,
/// which are set only at creation time.
class NewChildDraft {
  final String firstName;
  final String lastName;
  final DateTime birthDate;
  final Gender gender;
  final double weightKg;
  final double heightCm;
  final Set<String> conditions;

  const NewChildDraft({
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.gender,
    required this.weightKg,
    required this.heightCm,
    required this.conditions,
  });

  /// POST body — the full child record in snake_case. Mirrors
  /// [ChildProfile.toPatchJson] and adds `first_name`, `last_name`, and a
  /// `status` of `active`. `birth_date` is a zero-padded `YYYY-MM-DD`;
  /// `condition_ids` is the selected set (`[]` when none).
  Map<String, dynamic> toCreateJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'birth_date': ChildProfile._formatBirthDate(birthDate),
      'weight': weightKg,
      'height': heightCm,
      'gender': gender.apiValue,
      'status': 'active',
      'condition_ids': conditions.toList(),
    };
  }
}
