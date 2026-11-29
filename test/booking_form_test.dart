import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpBookingForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Finder reserveButton() => find.text('Reserve');

  Finder textField(String label) {
    return find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );
  }

  testWidgets('AC1: Reserve with every field empty shows required errors', (
    tester,
  ) async {
    await pumpBookingForm(tester);

    await tapVisible(tester, reserveButton());

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets(
    'AC2: Phone with fewer than 10 digits shows phone validation error',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(textField('Phone number'), '12345');
      await tapVisible(tester, reserveButton());

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    },
  );

  testWidgets(
    'AC3: Name with fewer than 3 characters shows name validation error',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(textField('Guest name'), 'Al');
      await tapVisible(tester, reserveButton());

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    },
  );

  testWidgets('AC4: Valid details and tapping Yes open Choose Your Room', (
    tester,
  ) async {
    await pumpBookingForm(tester);

    await tester.enterText(textField('Guest name'), 'Alice Smith');
    await tester.enterText(textField('Email address'), 'alice@example.com');
    await tester.enterText(textField('Phone number'), '1234567890');

    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('I accept the hotel policies'));

    await tapVisible(tester, reserveButton());
    await tester.pumpAndSettle();

    expect(find.text('Confirm Booking'), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('AC5: Typing a valid name removes the name validation error', (
    tester,
  ) async {
    await pumpBookingForm(tester);

    await tester.enterText(textField('Guest name'), 'Al');
    await tapVisible(tester, reserveButton());

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);

    await tester.enterText(textField('Guest name'), 'Alice');
    await tester.pump();

    expect(find.text('Name must have at least 3 characters'), findsNothing);
  });
}
