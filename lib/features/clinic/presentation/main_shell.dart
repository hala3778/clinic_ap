import 'package:clinic_app/features/clinic/presentation/doctor/doctor_dashboard.dart';
import 'package:clinic_app/features/clinic/presentation/patient/patient_dashboard.dart';
import 'package:flutter/material.dart';

class MainShell extends StatelessWidget {
  final String userName;
  final String role;
  final int userId;
  final int? doctorId;

  const MainShell({super.key, required this.userName, required this.role, required this.userId, this.doctorId});

  @override
  Widget build(BuildContext context) {
    if (role == 'doctor') {
      return DoctorDashboard(userName: userName, doctorId: doctorId ?? userId);
    }
    return PatientDashboard(userName: userName, patientId: userId);
  }
}
