import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();

  DateTime? _selectedDob;
  String _selectedGender = 'Male';
  bool _isSaving = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  /// ---------------- LOAD DATA ----------------
  Future<void> _loadUserData() async {
    _currentUser = _auth.currentUser;
    if (_currentUser == null) return;

    final doc =
        await _firestore.collection('users').doc(_currentUser!.uid).get();

    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = data['name'] ?? '';
      _selectedGender = data['gender'] ?? 'Male';

      if (data['dateOfBirth'] != null) {
        _selectedDob = (data['dateOfBirth'] as Timestamp).toDate();
        _dobController.text = _formatDate(_selectedDob!);
        _ageController.text = _calculateAge(_selectedDob!).toString();
      }

      setState(() {});
    }
  }

  /// ---------------- SAVE PROFILE ----------------
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() ||
        _currentUser == null ||
        _selectedDob == null) return;

    setState(() => _isSaving = true);

    try {
      final uid = _currentUser!.uid;
      final age = _calculateAge(_selectedDob!);

      await _firestore.collection('users').doc(uid).set({
        'name': _nameController.text.trim(),
        'gender': _selectedGender,
        'dateOfBirth': Timestamp.fromDate(_selectedDob!),
        'age': age,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _currentUser!.updateDisplayName(_nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// ---------------- DATE PICKER ----------------
  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(2015),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = _formatDate(picked);
        _ageController.text = _calculateAge(picked).toString();
      });
    }
  }

  int _calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.year}";
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Edit Profile",
            style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.8,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _profileHeader(),
              const SizedBox(height: 24),
              _profileCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileHeader() {
    return Column(
      children: const [
        CircleAvatar(
          radius: 38,
          backgroundColor: Color(0xFF2563EB),
          child: Icon(Icons.person, size: 42, color: Colors.white),
        ),
        SizedBox(height: 12),
        Text("Personal Information",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        Text("Update your profile details",
            style: TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _nameController,
            label: "Full Name",
            icon: Icons.person_outline,
            validator: (v) =>
                v == null || v.isEmpty ? "Name is required" : null,
          ),
          const SizedBox(height: 18),

          /// DOB FIELD (CALENDAR)
          GestureDetector(
            onTap: _pickDateOfBirth,
            child: AbsorbPointer(
              child: _buildTextField(
                controller: _dobController,
                label: "Date of Birth",
                icon: Icons.calendar_today_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? "Select date of birth" : null,
              ),
            ),
          ),
          const SizedBox(height: 18),

          /// AUTO AGE (READ-ONLY)
          _buildTextField(
            controller: _ageController,
            label: "Age (Auto-calculated)",
            icon: Icons.cake_outlined,
            enabled: false,
          ),

          const SizedBox(height: 18),
          _buildGenderSelector(),
          const SizedBox(height: 32),
          _saveButton(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return DropdownButtonFormField<String>(
      value: _selectedGender,
      decoration: InputDecoration(
        labelText: "Gender",
        prefixIcon: const Icon(Icons.wc_outlined),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'Male', child: Text('Male')),
        DropdownMenuItem(value: 'Female', child: Text('Female')),
        DropdownMenuItem(value: 'Other', child: Text('Other')),
      ],
      onChanged: (v) => setState(() => _selectedGender = v!),
    );
  }

  Widget _saveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _isSaving
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("Save Changes",
                style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
