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
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;
  TextStyle get errorStyle =>
      Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.red);

  @override
  void dispose() {
    _nameController.dispose();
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

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Room')),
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
                      value: RoomPreference.single,
                      label: Text('Single'),
                    ),
                    ButtonSegment(
                      value: RoomPreference.double,
                      label: Text('Double'),
                    ),
                    ButtonSegment(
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
                CheckboxListTile(
                  title: const Text('I accept the hotel policy'),
                  value: _accepted,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (bool? value) {
                    setState(() {
                      _accepted = value ?? false;
                      _policyError =
                          null; // Clear error when checkbox is checked
                    });
                  },
                ), // I accept the hotel policy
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
