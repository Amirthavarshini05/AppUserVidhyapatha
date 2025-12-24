import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'aptitude_test_landing.dart';

class ProfileSetupBasic extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final String? email;
  final SupabaseClient supabase;
  final Function(String)? onNavigate; // add this

  const ProfileSetupBasic({
    Key? key,
    this.initialData,
    this.email,
    required this.supabase,
    this.onNavigate, // <- add this
  }) : super(key: key);

  @override
  State<ProfileSetupBasic> createState() => _ProfileSetupBasicState();
}

class _ProfileSetupBasicState extends State<ProfileSetupBasic> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  late TextEditingController firstNameController;
  late TextEditingController middleNameController;
  late TextEditingController lastNameController;
  late TextEditingController dobController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController cityController;
  late TextEditingController stateController;
  late TextEditingController pincodeController;

  String qualification = '';
  String gender = '';
  String stream = '';

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final data = widget.initialData ?? {};
    firstNameController = TextEditingController(text: data['firstName'] ?? '');
    middleNameController =
        TextEditingController(text: data['middleName'] ?? '');
    lastNameController = TextEditingController(text: data['lastName'] ?? '');
    dobController = TextEditingController(text: data['dob'] ?? '');
    phoneController = TextEditingController(text: data['phone'] ?? '');
    addressController = TextEditingController(text: data['address'] ?? '');
    cityController = TextEditingController(text: data['city'] ?? '');
    stateController = TextEditingController(text: data['state'] ?? '');
    pincodeController = TextEditingController(text: data['pincode'] ?? '');

    qualification = data['qualification'] ?? '';
    gender = data['gender'] ?? '';
    stream = data['Stream'] ?? '';
  }

  @override
  void dispose() {
    firstNameController.dispose();
    middleNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    super.dispose();
  }

  Future<void> handleNext() async {
    if (!_formKey.currentState!.validate()) return;

    final email = widget.email ?? await widget.supabase.auth.currentUser?.email;
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Session expired. Please sign up again.')));
      return;
    }

    final payload = {
      'email': email,
      'first_name': firstNameController.text,
      'middle_name': middleNameController.text,
      'last_name': lastNameController.text,
      'dob': dobController.text,
      'phone': phoneController.text,
      'qualification': qualification,
      'gender': gender,
      'stream': stream,
    };

    setState(() => _loading = true);

    final response = await widget.supabase
        .from('profiles')
        .update(payload)
        .eq('email', email);

    setState(() => _loading = false);

    if (response.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save profile. Try again.')));
      return;
    }

    // ✅ Navigate using callback
    if (widget.onNavigate != null) {
      widget.onNavigate!('/aptitudeTestLanding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0FF),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            width: 500,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFC7CBFF), width: 2),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    'Profile Setup – General Info',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF444EE7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _buildTextField('First Name *', firstNameController),
                  _buildTextField('Middle Name', middleNameController),
                  _buildTextField('Last Name *', lastNameController),
                  _buildTextField('Date of Birth *', dobController,
                      type: TextInputType.datetime),
                  _buildTextField('Phone Number *', phoneController,
                      type: TextInputType.phone),
                  _buildDropdown('Qualification *', ['10', '12'], qualification,
                      (val) {
                    setState(() {
                      qualification = val!;
                      stream = '';
                    });
                  }),
                  if (qualification == '12')
                    _buildDropdown(
                        'Stream *',
                        ['PCMB', 'PCM', 'PCB', 'Arts/Commerce'],
                        stream,
                        (val) => setState(() => stream = val!)),
                  _buildDropdown(
                      'Gender *', ['male', 'female', 'other'], gender, (val) {
                    setState(() => gender = val!);
                  }),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loading ? null : handleNext,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      backgroundColor: const Color(0xFF444EE7),
                    ),
                    child: Text(_loading ? 'Saving...' : 'Save & Continue'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> options, String currentValue,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: currentValue.isEmpty ? null : currentValue,
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
