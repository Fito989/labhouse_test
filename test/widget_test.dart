import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wavelength/presentation/shared/widgets/app_empty.dart';

void main() {
  testWidgets('AppEmpty renders its icon, title, and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppEmpty(
            icon: Icons.favorite_border_rounded,
            title: 'No favorites yet',
            message: 'Tap the heart on any station to save it here.',
          ),
        ),
      ),
    );

    expect(find.text('No favorites yet'), findsOneWidget);
    expect(
      find.text('Tap the heart on any station to save it here.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });
}
