import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/skill.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'https://musthofa-ridho-myportofolio.pws.cs.ui.ac.id/api/v1';

const _skillJson = <String, dynamic>{
  'id': '11111111-1111-1111-1111-111111111111',
  'title': 'Dart',
  'description': 'Used for Flutter',
  'category': 'programming-language',
};

/// Builds an [ApiClient] whose HTTP layer is replaced by [handler].
ApiClient _clientWith(
  Future<http.Response> Function(http.Request request) handler, {
  String baseUrl = _baseUrl,
}) {
  return ApiClient(client: MockClient(handler), baseUrl: baseUrl);
}

void main() {
  group('public read endpoints', () {
    test('getSkills sends a plain GET and parses the list', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response(jsonEncode([_skillJson]), 200);
      });

      final skills = await api.getSkills();

      expect(seen.method, 'GET');
      expect(seen.url.toString(), '$_baseUrl/api/v1/skill/');
      expect(seen.headers.containsKey('Authorization'), isFalse);
      expect(skills, hasLength(1));
      expect(skills.single.id, _skillJson['id']);
      expect(skills.single.title, 'Dart');
      expect(skills.single.category, 'programming-language');
    });

    test('getExperiences ignores extra fields sent by the backend', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response(
          jsonEncode([
            {
              'id': '22222222-2222-2222-2222-222222222222',
              'title': 'Internship',
              'description': 'Backend work',
              'category': 'internship',
              'thumbnail': null,
              'started_at': '2026-11-01T00:00:00Z',
              'ended_at': null,
              'star_count': 3,
              'is_starred': false,
              'starred_by_names': '',
            },
          ]),
          200,
        );
      });

      final experiences = await api.getExperiences();

      expect(seen.url.toString(), '$_baseUrl/api/v1/experiences/');
      expect(experiences.single.title, 'Internship');
      expect(experiences.single.category, 'internship');
    });

    test('a trailing slash in the base URL does not double up', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response('[]', 200);
      }, baseUrl: '$_baseUrl/');

      await api.getSkills();

      expect(seen.url.toString(), '$_baseUrl/api/v1/skill/');
    });

    test('a non-2xx response throws ApiException with the status', () async {
      final api = _clientWith((request) async {
        return http.Response('boom', 500);
      });

      await expectLater(
        api.getSkills(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('token-protected write endpoints', () {
    test('createSkill sends the token and a JSON body without id', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response(jsonEncode(_skillJson), 201);
      });

      final created = await api.createSkill(
        const Skill(
          title: 'Dart',
          description: 'Used for Flutter',
          category: 'programming-language',
        ),
        token: 'abc123',
      );

      expect(seen.method, 'POST');
      expect(seen.url.toString(), '$_baseUrl/api/v1/skill/');
      expect(seen.headers['Authorization'], 'Token abc123');
      expect(seen.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(seen.body), {
        'title': 'Dart',
        'description': 'Used for Flutter',
        'category': 'programming-language',
      });
      // The server-assigned id is read back from the response.
      expect(created.id, _skillJson['id']);
    });

    test('createExperience sends the token to the experiences URL', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response(
          jsonEncode({
            'id': '22222222-2222-2222-2222-222222222222',
            'title': 'Internship',
            'description': 'Backend work',
            'category': 'internship',
          }),
          201,
        );
      });

      final created = await api.createExperience(
        const Experience(
          title: 'Internship',
          description: 'Backend work',
          category: 'internship',
        ),
        token: 'abc123',
      );

      expect(seen.method, 'POST');
      expect(seen.url.toString(), '$_baseUrl/api/v1/experiences/');
      expect(seen.headers['Authorization'], 'Token abc123');
      expect(created.id, '22222222-2222-2222-2222-222222222222');
    });

    test('createSkill surfaces 401 so the UI can clear the session', () async {
      final api = _clientWith((request) async {
        return http.Response('{"detail":"Invalid token."}', 401);
      });

      await expectLater(
        api.createSkill(
          const Skill(title: 'x', description: 'y', category: 'language'),
          token: 'expired',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('createSkill surfaces 400 for an invalid category', () async {
      final api = _clientWith((request) async {
        return http.Response('{"category":["not a valid choice."]}', 400);
      });

      await expectLater(
        api.createSkill(
          const Skill(title: 'x', description: 'y', category: 'Language'),
          token: 'abc123',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400),
        ),
      );
    });
  });

  group('authentication', () {
    test('obtainToken posts credentials to the slash-terminated URL', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response(jsonEncode({'token': 'tok-1'}), 200);
      });

      final token = await api.obtainToken('ridho', 'secret');

      expect(seen.method, 'POST');
      // Django redirects (301) a POST without the trailing slash.
      expect(seen.url.toString(), '$_baseUrl/api/v1/auth/token/');
      expect(Uri.splitQueryString(seen.body), {
        'username': 'ridho',
        'password': 'secret',
      });
      expect(token, 'tok-1');
    });

    test('obtainToken throws ApiException on bad credentials', () async {
      final api = _clientWith((request) async {
        return http.Response('{"non_field_errors":["Unable to log in"]}', 400);
      });

      await expectLater(
        api.obtainToken('ridho', 'wrong'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400),
        ),
      );
    });

    test('logout posts the token to the slash-terminated URL', () async {
      late http.Request seen;
      final api = _clientWith((request) async {
        seen = request;
        return http.Response('', 204);
      });

      await api.logout(token: 'tok-1');

      expect(seen.method, 'POST');
      expect(seen.url.toString(), '$_baseUrl/api/v1/auth/logout/');
      expect(seen.headers['Authorization'], 'Token tok-1');
    });
  });
}
