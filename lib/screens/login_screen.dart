
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../state/app_state.dart';
import 'admin_dashboard_screen.dart';
import 'student_dashboard_screen.dart';
import 'teacher_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole _role = UserRole.teacher;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _otpRequested = false;
  String? _error;

  // Demo-only OTP. This does not send an SMS.
  static const String _demoOtp = '123456';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String get _demoPhone {
    switch (_role) {
      case UserRole.admin:
        return '9000000001';
      case UserRole.teacher:
        return '9000000002';
      case UserRole.student:
        return '9000000003';
    }
  }

  String get _roleLabel {
    switch (_role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.student:
        return 'Student';
    }
  }

  void _requestOtp() {
    FocusScope.of(context).unfocus();

    if (_phoneController.text.trim() != _demoPhone) {
      setState(() {
        _error = 'Use the demo phone number shown for $_roleLabel.';
      });
      return;
    }

    setState(() {
      _otpRequested = true;
      _error = null;
      _otpController.clear();
    });
  }

  void _verifyOtp() {
    FocusScope.of(context).unfocus();

    if (!_otpRequested) {
      setState(() => _error = 'Please request the demo OTP first.');
      return;
    }

    if (_otpController.text.trim() != _demoOtp) {
      setState(() => _error = 'Incorrect OTP. Use the demo code shown below.');
      return;
    }

    final appState = context.read<AppState>();
    appState.setRole(_role);

    Widget destination;
    switch (_role) {
      case UserRole.admin:
        destination = const AdminDashboardScreen();
      case UserRole.teacher:
        destination = const TeacherDashboardScreen();
      case UserRole.student:
        destination = const StudentDashboardScreen();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.school_rounded,
                        size: 64,
                        color: Color(0xFF2E6AE8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'EduWatch',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Smart Classroom Assessment',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<UserRole>(
                        value: _role,
                        decoration: const InputDecoration(
                          labelText: 'Demo account role',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: UserRole.admin,
                            child: Text('Admin'),
                          ),
                          DropdownMenuItem(
                            value: UserRole.teacher,
                            child: Text('Teacher'),
                          ),
                          DropdownMenuItem(
                            value: UserRole.student,
                            child: Text('Student'),
                          ),
                        ],
                        onChanged: (role) {
                          if (role == null) return;
                          setState(() {
                            _role = role;
                            _otpRequested = false;
                            _otpController.clear();
                            _error = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Demo phone number: $_demoPhone',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_android),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _requestOtp,
                        child: const Text('Request demo OTP'),
                      ),
                      if (_otpRequested) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: 'Enter OTP',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                        ),
                        const Text(
                          'Demo OTP: 123456',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _verifyOtp,
                          icon: const Icon(Icons.login),
                          label: const Text('Verify and continue'),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Text(
                        'Demonstration only. No SMS is sent. '
                        'Use the displayed demo phone number and OTP.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
