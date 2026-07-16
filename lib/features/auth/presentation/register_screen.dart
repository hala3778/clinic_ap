import 'package:clinic_app/core/constants/api_constants.dart';
import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/custom_text_field.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/auth/presentation/login_screen.dart';
import 'package:clinic_app/features/clinic/presentation/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _feeController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String _selectedRole = 'patient';
  int? _selectedSpecialtyId;

  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _specialties = [];
  bool _loadingSpecialties = false;

  @override
  void initState() {
    super.initState();
    _fetchSpecialties();
  }

  Future<void> _fetchSpecialties() async {
    setState(() => _loadingSpecialties = true);
    try {
      final data = await _api.get(ApiConstants.specialties) as List;
      setState(() {
        _specialties = data.cast<Map<String, dynamic>>();
        _loadingSpecialties = false;
      });
    } catch (e) {
      setState(() => _loadingSpecialties = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      fullName: _nameController.text.trim(),
      mail: _emailController.text.trim(),
      password: _passController.text,
      role: _selectedRole,
      specialtyId: _selectedRole == 'doctor' ? _selectedSpecialtyId : null,
      consultationFee: _selectedRole == 'doctor' ? double.tryParse(_feeController.text.trim()) : null,
    );

    if (!mounted) return;

    if (success && auth.user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainShell(
            userName: auth.user!.fullName,
            role: auth.user!.role,
            userId: auth.user!.id,
            doctorId: auth.user!.doctorId,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Registration failed'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != _passController.text) return 'Passwords do not match';
    return null;
  }

  String? _validateFee(String? value) {
    if (value == null || value.trim().isEmpty) return 'Consultation fee is required';
    final fee = double.tryParse(value.trim());
    if (fee == null || fee <= 0) return 'Enter a valid fee amount';
    return null;
  }

  String? _validateSpecialty(int? value) {
    if (_selectedRole == 'doctor' && value == null) return 'Please select a specialty';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 40,
                bottom: 50,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.person_add_rounded, size: 38, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Create Account",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Join us to get started",
                    style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRoleToggle(),
                    const SizedBox(height: 24),
                    CustomTextField(
                      label: "Full Name",
                      controller: _nameController,
                      prefixIcon: Icons.person_outline_rounded,
                      hint: "Enter your full name",
                      validator: _validateName,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: "Email",
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      hint: "Enter your email",
                      validator: _validateEmail,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: "Password",
                      controller: _passController,
                      isPassword: _obscurePassword,
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: "Create a password",
                      validator: _validatePassword,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      textInputAction: TextInputAction.next,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: AppColors.textGrey, size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: "Confirm Password",
                      controller: _confirmPassController,
                      isPassword: _obscureConfirm,
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: "Confirm your password",
                      validator: _validateConfirmPassword,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      textInputAction: TextInputAction.done,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        icon: Icon(
                          _obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: AppColors.textGrey, size: 22,
                        ),
                      ),
                    ),
                    if (_selectedRole == 'doctor') ...[
                      const SizedBox(height: 20),
                      _buildSpecialtyDropdown(),
                      const SizedBox(height: 20),
                      CustomTextField(
                        label: "Consultation Fee (\$)",
                        controller: _feeController,
                        prefixIcon: Icons.attach_money_rounded,
                        hint: "Enter your consultation fee",
                        keyboardType: TextInputType.number,
                        validator: _validateFee,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: auth.loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.5),
                          elevation: 4,
                          shadowColor: AppColors.primaryBlue.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: auth.loading
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Text("Create Account", style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Already have an account? ", style: TextStyle(fontSize: 15, color: AppColors.textGrey)),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen())),
                          child: const Text("Sign In", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildRoleOption('patient', 'Patient', Icons.person_rounded),
          _buildRoleOption('doctor', 'Doctor', Icons.medical_services_rounded),
        ],
      ),
    );
  }

  Widget _buildRoleOption(String value, String label, IconData icon) {
    final selected = _selectedRole == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedRole = value;
          if (value == 'patient') _selectedSpecialtyId = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected ? [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.3), blurRadius: 8)] : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: selected ? Colors.white : AppColors.textGrey),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialtyDropdown() {
    return FormField<int>(
      validator: _validateSpecialty,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specialty',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMain),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _loadingSpecialties ? null : () => _showSpecialtyPicker(field),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(16),
                  border: field.hasError
                      ? Border.all(color: AppColors.error, width: 1.5)
                      : null,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.medical_services_outlined, color: AppColors.primaryBlue, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _loadingSpecialties
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlue),
                            )
                          : Text(
                              _selectedSpecialtyId != null
                                  ? _specialties.firstWhere(
                                      (s) => s['id'] == _selectedSpecialtyId,
                                      orElse: () => {'name': 'Select specialty'},
                                    )['name'] as String
                                  : 'Select specialty',
                              style: TextStyle(
                                fontSize: 16,
                                color: _selectedSpecialtyId != null ? AppColors.textMain : AppColors.textGrey,
                              ),
                            ),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textGrey, size: 24),
                  ],
                ),
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 6),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(fontSize: 12, color: AppColors.error),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showSpecialtyPicker(FormFieldState<int> field) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Specialty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textMain),
              ),
              const SizedBox(height: 16),
              ..._specialties.map((s) {
                final isSelected = _selectedSpecialtyId == s['id'];
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSpecialtyId = s['id'] as int);
                    field.didChange(s['id'] as int);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primaryBlue : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          s['name'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? AppColors.primaryBlue : AppColors.textMain,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
