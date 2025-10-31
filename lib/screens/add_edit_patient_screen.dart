import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:glassmorphism/glassmorphism.dart';
import '../providers/patient_provider.dart';
import '../models/patient.dart';
import 'package:image_picker/image_picker.dart'; // Add back for mobile

class AddEditPatientScreen extends StatefulWidget {
  const AddEditPatientScreen({super.key});

  @override
  State<AddEditPatientScreen> createState() => _AddEditPatientScreenState();
}

class _AddEditPatientScreenState extends State<AddEditPatientScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  int _age = 30;
  String _gender = 'Male';
  DateTime? _dob;
  String? _photoPath;
  final List<String> _medicalTags = [];
  final List<String> _tagOptions = [
    'Diabetes', 'Hypertension', 'Asthma', 'Allergic to Penicillin',
    'Heart Disease', 'Epilepsy', 'Pregnant', 'Smoker'
  ];

  Patient? _patient;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final patient = ModalRoute.of(context)?.settings.arguments as Patient?;
    if (patient != null && _patient == null) {
      _patient = patient;
      _nameController.text = patient.name;
      _phoneController.text = patient.phone;
      _emailController.text = patient.email;
      _addressController.text = patient.address;
      _notesController.text = patient.notes;
      _age = patient.age;
      _gender = patient.gender;
      _dob = patient.dateOfBirth;
      _photoPath = patient.photoPath;
      _medicalTags.addAll(patient.medicalTags);
    }
  }

  Future<void> _pickImage() async {
    if (!kIsWeb) {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() => _photoPath = pickedFile.path);
      }
    } else {
      setState(() => _photoPath = 'assets/avatar_placeholder.png');
    }
  }

  Future<void> _pickDOB() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _dob = date;
        _age = DateTime.now().year - date.year;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _patient == null ? 'Add Patient' : 'Edit Patient',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.15),
              theme.colorScheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxHeight = constraints.maxHeight - keyboard - 100;
                const cardWidth = 380.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 20,
                    bottom: keyboard + 20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: cardWidth),
                      child: SizedBox(
                        height: maxHeight,
                        child: GlassmorphicContainer(
                          width: cardWidth,
                          height: maxHeight,
                          borderRadius: 28,
                          blur: 18,
                          border: 1.5,
                          linearGradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(isDark ? 0.1 : 0.25),
                              Colors.white.withOpacity(isDark ? 0.05 : 0.15),
                            ],
                          ),
                          borderGradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.6),
                              Colors.white.withOpacity(0.1),
                            ],
                          ),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(28),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: _pickImage,
                                    child: CircleAvatar(
                                      radius: 50,
                                      backgroundImage: _photoPath != null
                                          ? (_photoPath!.startsWith('assets/')
                                              ? AssetImage(_photoPath!)
                                              : FileImage(File(_photoPath!))) as ImageProvider
                                          : const AssetImage('assets/avatar_placeholder.png'),
                                      child: _photoPath == null
                                          ? const Icon(Icons.add_a_photo, size: 40)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _patient == null ? 'New Patient' : 'Update Details',
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildTextField(
                                    controller: _nameController,
                                    icon: FontAwesomeIcons.user,
                                    label: 'Full Name *',
                                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildTextField(
                                    controller: _phoneController,
                                    icon: FontAwesomeIcons.phone,
                                    label: 'Phone',
                                    keyboardType: TextInputType.phone,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildTextField(
                                    controller: _emailController,
                                    icon: FontAwesomeIcons.envelope,
                                    label: 'Email',
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildTextField(
                                    controller: _addressController,
                                    icon: FontAwesomeIcons.locationDot,
                                    label: 'Address',
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(child: _buildDOBField(theme)),
                                      const SizedBox(width: 16),
                                      Expanded(child: _buildAgeDisplay(theme)),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  _buildGenderChips(theme),
                                  const SizedBox(height: 20),
                                  _buildMedicalTags(theme),
                                  const SizedBox(height: 20),
                                  _buildTextField(
                                    controller: _notesController,
                                    icon: FontAwesomeIcons.noteSticky,
                                    label: 'Notes',
                                    maxLines: 3,
                                  ),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _savePatient,
                                      child: Text(
                                        _patient == null ? 'Add Patient' : 'Update Patient',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)),
      ),
      style: const TextStyle(fontSize: 15),
      validator: validator,
    );
  }

  Widget _buildDOBField(ThemeData theme) {
    return InkWell(
      onTap: _pickDOB,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          prefixIcon: const Icon(FontAwesomeIcons.calendar),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          _dob != null
              ? '${_dob!.day}/${_dob!.month}/${_dob!.year}'
              : 'Tap to select',
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }

  Widget _buildAgeDisplay(ThemeData theme) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Age',
        prefixIcon: const Icon(FontAwesomeIcons.cakeCandles),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text('$_age years', style: const TextStyle(fontSize: 15)),
    );
  }

  Widget _buildGenderChips(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: ['Male', 'Female', 'Other'].map((g) {
            final isSelected = _gender == g;
            return ChoiceChip(
              label: Text(g),
              selected: isSelected,
              onSelected: (_) => setState(() => _gender = g),
              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
              avatar: isSelected
                  ? Icon(
                      g == 'Male' ? FontAwesomeIcons.mars : g == 'Female' ? FontAwesomeIcons.venus : FontAwesomeIcons.venusMars,
                      size: 16,
                      color: theme.colorScheme.primary,
                    )
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: isSelected ? theme.colorScheme.primary : Colors.grey.withOpacity(0.5)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMedicalTags(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Medical Tags', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _tagOptions.map((tag) {
            final isSelected = _medicalTags.contains(tag);
            return FilterChip(
              label: Text(tag),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  isSelected ? _medicalTags.remove(tag) : _medicalTags.add(tag);
                });
              },
              selectedColor: Colors.red.withOpacity(0.2),
              checkmarkColor: Colors.red,
            );
          }).toList(),
        ),
      ],
    );
  }

  void _savePatient() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<PatientProvider>();
      final patient = Patient(
        id: _patient?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        age: _age,
        gender: _gender,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
        photoPath: _photoPath,
        dateOfBirth: _dob,
        medicalTags: _medicalTags,
      );

      if (_patient == null) {
        provider.addPatient(patient);
      } else {
        provider.updatePatient(patient);
      }
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}