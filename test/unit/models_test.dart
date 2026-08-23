import 'package:flutter_test/flutter_test.dart';
import 'package:profile_explorer/data/models/auth_tokens.dart';
import 'package:profile_explorer/data/models/user_post.dart';
import 'package:profile_explorer/data/models/user_profile.dart';

void main() {
  test('AuthTokens parses access and refresh tokens', () {
    final tokens = AuthTokens.fromJson({
      'accessToken': 'access-123',
      'refreshToken': 'refresh-456',
    });

    expect(tokens.accessToken, 'access-123');
    expect(tokens.refreshToken, 'refresh-456');
    expect(tokens.isValid, isTrue);
  });

  test('UserProfile fullName and JSON round-trip', () {
    final json = {
      'id': 1,
      'firstName': 'Emily',
      'lastName': 'Johnson',
      'email': 'emily@example.com',
      'phone': '123',
      'username': 'emilys',
      'image': 'https://example.com/a.png',
      'age': 28,
      'gender': 'female',
      'birthDate': '1996-5-30',
      'bloodGroup': 'O-',
      'height': 170.5,
      'weight': 60.2,
      'eyeColor': 'Green',
      'hair': {'color': 'Brown', 'type': 'Curly'},
      'address': {
        'address': '1 Main',
        'city': 'Phoenix',
        'state': 'AZ',
        'postalCode': '10001',
        'country': 'US',
      },
      'company': {'name': 'Acme', 'title': 'Engineer', 'department': 'R&D'},
      'university': 'State U',
    };

    final user = UserProfile.fromJson(json);
    expect(user.fullName, 'Emily Johnson');
    expect(user.company.name, 'Acme');
    expect(UserProfile.fromJson(user.toJson()).email, 'emily@example.com');
  });

  test('UserPost parses nested reactions map', () {
    final post = UserPost.fromJson({
      'id': 10,
      'title': 'Hello',
      'body': 'World',
      'userId': 1,
      'tags': ['a', 'b'],
      'reactions': {'likes': 5, 'dislikes': 1},
    });

    expect(post.likes, 5);
    expect(post.dislikes, 1);
    expect(post.tags, ['a', 'b']);
  });
}
