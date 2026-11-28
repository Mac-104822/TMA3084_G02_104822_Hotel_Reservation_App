import 'package:material_ui/material_ui.dart';

import 'booking_form_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(home: BookingFormPage());
}
