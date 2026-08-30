import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:theekkart/core/utils/formatters.dart';
import 'package:theekkart/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('mobile accepts a valid Indian number', () {
      expect(Validators.mobile('9876543210'), isNull);
    });

    test('mobile rejects short / bad numbers', () {
      expect(Validators.mobile('12345'), isNotNull);
      expect(Validators.mobile('1234567890'), isNotNull); // must start 6-9
    });

    test('pincode wants exactly 6 digits', () {
      expect(Validators.pincode('462011'), isNull);
      expect(Validators.pincode('4620'), isNotNull);
    });
  });

  group('Formatters', () {
    test('money renders whole rupees without paise', () {
      expect(Formatters.money(249), '₹249');
    });

    test('itemCount is singular / plural aware', () {
      expect(Formatters.itemCount(1), '1 item');
      expect(Formatters.itemCount(3), '3 items');
    });
  });

  testWidgets('MaterialApp smoke', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('ok'))));
    expect(find.text('ok'), findsOneWidget);
  });
}
