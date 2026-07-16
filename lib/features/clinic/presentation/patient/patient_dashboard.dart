import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/wavy_bottom_nav_bar.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/clinic/presentation/patient/book_appointment_screen.dart';
import 'package:clinic_app/features/clinic/presentation/patient/doctors_list_screen.dart';
import 'package:clinic_app/features/clinic/presentation/patient/my_appointments_screen.dart';
import 'package:clinic_app/features/clinic/presentation/patient/patient_appointment_detail_screen.dart';
import 'package:clinic_app/features/clinic/services/appointment_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientDashboard extends StatefulWidget {
  final String userName;
  final int patientId;
  const PatientDashboard({super.key, required this.userName, required this.patientId});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  int _currentIndex = 0;
  Widget? _subPage;

  void _openSubPage(Widget page) => setState(() => _subPage = page);
  void _closeSubPage() => setState(() => _subPage = null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _subPage ??
          IndexedStack(
            index: _currentIndex,
            children: [
              DoctorsListScreen(
                userName: widget.userName,
                onBookDoctor: (doctor) {
                  _openSubPage(
                    BookAppointmentScreen(
                      doctor: doctor,
                      onClose: _closeSubPage,
                      onConfirm: (date) async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final token = context.read<AuthProvider>().tokenValue;
                          final api = ApiService(getToken: () => token);
                          final appointmentService = AppointmentService(api);
                          await appointmentService.create(
                            patientId: widget.patientId,
                            doctorId: doctor.id,
                            appointmentDate: date,
                          );
                          messenger.showSnackBar(
                            SnackBar(
                              content: const Text('Appointment booked successfully!'),
                              backgroundColor: AppColors.accent,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                          _closeSubPage();
                        } catch (e) {
                          final msg = e.toString().replaceFirst(RegExp(r'ApiException\(\d+\):\s*'), '');
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Booking failed: $msg'),
                              backgroundColor: AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
              MyAppointmentsScreen(
                patientId: widget.patientId,
                onViewAppointment: (appointment) {
                  _openSubPage(
                    PatientAppointmentDetailScreen(
                      appointment: appointment,
                      onClose: _closeSubPage,
                    ),
                  );
                },
              ),
            ],
          ),
      bottomNavigationBar: WavyBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (_subPage != null) _closeSubPage();
          setState(() => _currentIndex = index);
        },
        items: const [
          WavyNavItem(icon: Icons.medical_services_rounded, label: 'Doctors'),
          WavyNavItem(icon: Icons.calendar_today_rounded, label: 'Appointments'),
        ],
      ),
    );
  }
}
