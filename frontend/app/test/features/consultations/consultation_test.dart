import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/consultations/models/consultation.dart';
import 'package:app/features/consultations/models/message.dart';

void main() {
  group('Consultation.fromJson', () {
    Map<String, dynamic> baseJson() => {
          'id': 'c1',
          'childId': 'ch1',
          'title': 'Consulta · 10 jun 2026',
          'status': 'ACTIVE',
          'riskLevel': 'MEDIUM',
          'possibleCondition': 'Bronquitis',
          'symptoms': ['tos', 'fiebre'],
          'recommendations': ['Hidratación', 'Reposo'],
          'startedAt': '2026-06-10T14:00:00.000Z',
          'closedAt': null,
          'updatedAt': '2026-06-10T14:30:00.000Z',
          'child': {
            'id': 'ch1',
            'firstName': 'Valeria',
            'lastName': 'Gómez',
            'birthDate': '2023-03-08T00:00:00.000Z',
          },
          'messages': [
            {
              'id': 'm1',
              'role': 'USER',
              'content': 'Hola',
              'createdAt': '2026-06-10T14:00:00.000Z',
            },
            {
              'id': 'm2',
              'role': 'ASSISTANT',
              'content': '¿Qué síntomas tiene?',
              'createdAt': '2026-06-10T14:01:00.000Z',
            },
          ],
        };

    test('parses all fields, enums and nested child name', () {
      final c = Consultation.fromJson(baseJson());

      expect(c.id, 'c1');
      expect(c.childId, 'ch1');
      expect(c.status, ConsultationStatus.active);
      expect(c.isActive, true);
      expect(c.riskLevel, RiskLevel.medium);
      expect(c.possibleCondition, 'Bronquitis');
      expect(c.symptoms, ['tos', 'fiebre']);
      expect(c.recommendations, ['Hidratación', 'Reposo']);
      expect(c.childFullName, 'Valeria Gómez');
      expect(c.messages.length, 2);
      expect(c.messages.first.isUser, true);
      expect(c.hasAssessment, true);
    });

    test('parses CLOSED status', () {
      final json = baseJson()
        ..['status'] = 'CLOSED'
        ..['closedAt'] = '2026-06-11T09:00:00.000Z';
      final c = Consultation.fromJson(json);

      expect(c.status, ConsultationStatus.closed);
      expect(c.isClosed, true);
      expect(c.closedAt, isNotNull);
    });

    test('defensively handles null/absent assessment fields', () {
      final json = baseJson()
        ..['riskLevel'] = null
        ..['possibleCondition'] = null
        ..['symptoms'] = null
        ..['recommendations'] = null
        ..remove('messages');
      final c = Consultation.fromJson(json);

      expect(c.riskLevel, RiskLevel.unknown);
      expect(c.possibleCondition, isNull);
      expect(c.symptoms, isEmpty);
      expect(c.recommendations, isEmpty);
      expect(c.messages, isEmpty);
      expect(c.hasAssessment, false);
    });

    test('drops blank entries from symptoms/recommendations lists', () {
      final json = baseJson()
        ..['symptoms'] = ['tos', '', '  ', 'fiebre']
        ..['recommendations'] = [''];
      final c = Consultation.fromJson(json);

      expect(c.symptoms, ['tos', 'fiebre']);
      expect(c.recommendations, isEmpty);
    });
  });

  group('Message.fromJson', () {
    test('maps role and defaults unknown roles to assistant', () {
      final user = Message.fromJson({
        'id': 'm1',
        'role': 'USER',
        'content': 'Hola',
        'createdAt': '2026-06-10T14:00:00.000Z',
      });
      final other = Message.fromJson({
        'id': 'm2',
        'role': 'SYSTEM',
        'content': 'x',
        'createdAt': '2026-06-10T14:00:00.000Z',
      });

      expect(user.role, MessageRole.user);
      expect(user.isUser, true);
      expect(other.role, MessageRole.assistant);
    });

    test('local message carries no id', () {
      final m = Message.local(
        role: MessageRole.user,
        content: 'pendiente',
        createdAt: DateTime(2026, 6, 10),
      );
      expect(m.id, '');
      expect(m.isUser, true);
    });
  });
}
