import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/profile/models/child_profile.dart';

void main() {
  group('NewChildDraft.toCreateJson', () {
    NewChildDraft draft({
      Set<String> conditions = const {},
      Gender gender = Gender.male,
    }) {
      return NewChildDraft(
        firstName: 'Valeria',
        lastName: 'Gómez',
        birthDate: DateTime(2023, 3, 8),
        gender: gender,
        weightKg: 12.5,
        heightCm: 90,
        conditions: conditions,
      );
    }

    test('serializes the full record in snake_case with status active', () {
      final json = draft(conditions: {'c1', 'c2'}).toCreateJson();

      expect(json['first_name'], 'Valeria');
      expect(json['last_name'], 'Gómez');
      expect(json['weight'], 12.5);
      expect(json['height'], 90);
      expect(json['gender'], 'male');
      expect(json['status'], 'active');
      expect(json['condition_ids'], containsAll(['c1', 'c2']));
    });

    test('zero-pads birth_date as YYYY-MM-DD', () {
      final json = draft().toCreateJson();
      expect(json['birth_date'], '2023-03-08');
    });

    test('emits an empty condition_ids list when none selected', () {
      final json = draft().toCreateJson();
      expect(json['condition_ids'], isEmpty);
    });

    test('female gender maps to "female"', () {
      final json = draft(gender: Gender.female).toCreateJson();
      expect(json['gender'], 'female');
    });
  });
}
