import 'package:material_ui/material_ui.dart';

import 'validators.dart';
import 'room_list_page.dart';
import 'room_type.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;
  String _answer = 'No answer yet';
  TextStyle get errorStyle =>
      Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.red);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null; // Clear error when a date is picked
    });
  }

  Future<void> _confirmBooking() async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Booking'),
          content: const Text('Is the information provided accurate?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'no'),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'yes'),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    setState(() => _answer = result ?? 'closed');

    if (_answer == 'yes') {
      final guest = _nameController.text.trim();
      final checkInText = MaterialLocalizations.of(context)
          .formatShortDate(_checkIn!);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RoomListPage(
            preferred: _room,
            guests: _guests.round(),
            checkIn: checkInText,
          ),
        ),
      );
    } else {
      return;
    }
  }

  void _readPolicy() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SizedBox(
            height: 300,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const ListTile(
                  title: Text(
                    'Hotel Policies',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                const ListTile(
                  title: Text(
                    'Please review the following hotel policies carefuly before confirming your reservation.',
                  ),
                  shape: Border(bottom: BorderSide(color: Colors.grey)),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(
                        title: Text('1. Check-in & Check-out'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('- Check-in time starts at 3:00 PM.'),
                            Text('- Check-out time is before 12:00 PM.'),
                            Text(
                              '- Early check-in and late check-out are subject to availability and may incur additional charges.',
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'By accepting these policies, you acknowledge that you have read and agreed to follow the hotel\'s terms and conditions',
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    _confirmBooking();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch, // children stretched to the width
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Guest name',
                    border: OutlineInputBorder(),
                  ),
                  validator: validateName,
                ), // Guest name
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    border: OutlineInputBorder(),
                  ),
                  validator: validateEmail,
                ), // Email address
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    border: OutlineInputBorder(),
                  ),
                  validator: validatePhone,
                ), // Phone number
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _checkIn == null
                        ? 'Choose check-in date'
                        : MaterialLocalizations.of(context)
                              .formatShortDate(_checkIn!),
                  ),
                ), // Choose check-in date
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(_dateError!, style: errorStyle),
                  ),
                const SizedBox(height: 16),
                Text('Guests: ${_guests.round()}'),
                Slider(
                  value: _guests,
                  min: 1,
                  max: 6,
                  divisions: 5,
                  label: _guests.round().toString(),
                  onChanged: (value) {
                    setState(() {
                      _guests = value;
                    });
                  },
                ), // Guests, 1 to 6
                const SizedBox(height: 16),
                SegmentedButton<RoomPreference>(
                  segments: const [
                    ButtonSegment(
                      icon: Icon(Icons.person),
                      value: RoomPreference.single,
                      label: Text('Single'),
                    ),
                    ButtonSegment(
                      icon: Icon(Icons.people),
                      value: RoomPreference.double,
                      label: Text('Double'),
                    ),
                    ButtonSegment(
                      icon: Icon(Icons.family_restroom),
                      value: RoomPreference.family,
                      label: Text('Family'),
                    ),
                  ],
                  selected: {_room},
                  onSelectionChanged: (Set<RoomPreference> next) =>
                      setState(() => _room = next.first),
                ), // Single, Double, Family
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Include breakfast'),
                  value: _breakfast,
                  onChanged: (value) {
                    setState(() {
                      _breakfast = value;
                    });
                  },
                ), // Include breakfast
                const SizedBox(height: 16),
                TextButton(
                  style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                  onPressed: _readPolicy,
                  child: Text(
                    'Hotel Policies',
                    style: TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('I accept the hotel policies'),
                  value: _accepted,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (bool? value) {
                    setState(() {
                      _accepted = value ?? false;
                      _policyError =
                          null; // Clear error when checkbox is checked
                    });
                  },
                ), // I accept the hotel policies
                if (_policyError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(_policyError!, style: errorStyle),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _submit,
                  child: const Text(
                    'Reserve',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ), // Reserve
              ],
            ),
          ),
        ),
      ),
    );
  }
}
