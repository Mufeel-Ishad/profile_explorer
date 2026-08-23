import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile_explorer/data/models/user_profile.dart';
import 'package:profile_explorer/ui/widgets/user_list_tile.dart';

void main() {
  testWidgets('UserListTile shows name and email', (tester) async {
    const user = UserProfile(
      id: 1,
      firstName: 'Emily',
      lastName: 'Johnson',
      email: 'emily@example.com',
      phone: '123',
      username: 'emilys',
      image: '',
      age: 28,
      gender: 'female',
      birthDate: '1996-5-30',
      bloodGroup: 'O-',
      height: 170,
      weight: 60,
      eyeColor: 'Green',
      hair: UserHair(color: 'Brown', type: 'Curly'),
      address: UserAddress(
        address: '1 Main',
        city: 'Phoenix',
        state: 'AZ',
        postalCode: '1',
        country: 'US',
      ),
      company: UserCompany(name: 'Acme', title: 'Eng', department: 'R&D'),
      university: 'State U',
    );

    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UserListTile(user: user, onTap: () => tapped = true),
        ),
      ),
    );

    expect(find.text('Emily Johnson'), findsOneWidget);
    expect(find.text('emily@example.com'), findsOneWidget);
    await tester.tap(find.byType(UserListTile));
    expect(tapped, isTrue);
  });

  testWidgets('Login form validates empty username', (tester) async {
    // Lightweight form behavior check without full auth wiring.
    final key = GlobalKey<FormState>();
    final username = TextEditingController();
    final password = TextEditingController(text: 'x');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: Column(
              children: [
                TextFormField(
                  controller: username,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username is required';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: password,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                ElevatedButton(
                  onPressed: () => key.currentState!.validate(),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Username is required'), findsOneWidget);
  });
}
