import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// =============================================
/// Auto Marketplace - Widget Tests
/// =============================================
/// Test structure for presentation layer
/// =============================================

void main() {
  group('Widget Tests - Basic Components', () {
    testWidgets('should render app title correctly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                title: const Text('Auto Marketplace'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Auto Marketplace'), findsOneWidget);
    });

    testWidgets('should render search bar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                hintText: 'Поиск автомобилей...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Поиск автомобилей...'), findsOneWidget);
    });

    testWidgets('should render bottom navigation bar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Главная',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Поиск',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle),
                  label: 'Добавить',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite),
                  label: 'Избранное',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Главная'), findsOneWidget);
      expect(find.text('Поиск'), findsOneWidget);
      expect(find.text('Добавить'), findsOneWidget);
      expect(find.text('Избранное'), findsOneWidget);
      expect(find.text('Профиль'), findsOneWidget);
    });

    testWidgets('should toggle favorite button', (tester) async {
      bool isFavorite = false;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      isFavorite = !isFavorite;
                    });
                  },
                ),
              );
            },
          ),
        ),
      );

      // Initially not favorite
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      // Tap to favorite
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      // Now is favorite
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });

  group('Widget Tests - Form Validation', () {
    testWidgets('should show error for empty email', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email обязателен';
                  }
                  if (!value.contains('@')) {
                    return 'Некорректный email';
                  }
                  return null;
                },
                onSaved: (value) {},
              ),
            ),
          ),
        ),
      );

      // Validate empty form
      formKey.currentState!.validate();
      await tester.pump();

      expect(find.text('Email обязателен'), findsOneWidget);
    });

    testWidgets('should validate password length', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                initialValue: 'short',
                decoration: const InputDecoration(
                  labelText: 'Пароль',
                ),
                validator: (value) {
                  if (value == null || value.length < 8) {
                    return 'Минимум 8 символов';
                  }
                  return null;
                },
              ),
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();

      expect(find.text('Минимум 8 символов'), findsOneWidget);
    });
  });

  group('Widget Tests - Theme', () {
    testWidgets('should render in light theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const Scaffold(
            body: Center(
              child: Text('Light Theme'),
            ),
          ),
        ),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, isNull); // Uses theme default
    });

    testWidgets('should render in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: Center(
              child: Text('Dark Theme'),
            ),
          ),
        ),
      );

      expect(find.text('Dark Theme'), findsOneWidget);
    });
  });
}
