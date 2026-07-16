import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/status_chip.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/clinic/data/models/appointment_model.dart';
import 'package:clinic_app/features/clinic/data/models/doctor_model.dart';
import 'package:clinic_app/features/clinic/services/doctor_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PatientAppointmentDetailScreen extends StatefulWidget {
  final AppointmentModel appointment;
  final VoidCallback? onClose;
  const PatientAppointmentDetailScreen({super.key, required this.appointment, this.onClose});

  @override
  State<PatientAppointmentDetailScreen> createState() => _PatientAppointmentDetailScreenState();
}

class _PatientAppointmentDetailScreenState extends State<PatientAppointmentDetailScreen> {
  DoctorModel? _doctor;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDoctor();
  }

  Future<void> _loadDoctor() async {
    try {
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final doctorService = DoctorService(api);
      final doctors = await doctorService.fetchDoctors();
      if (!mounted) return;
      final found = doctors.where((d) => d.id == widget.appointment.doctorId);
      setState(() {
        _doctor = found.isNotEmpty ? found.first : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.appointment;
    final dateStr = DateFormat('EEEE, MMMM dd, yyyy').format(appointment.appointmentDate);
    final timeStr = DateFormat('hh:mm a').format(appointment.appointmentDate);
    final isCompleted = appointment.status == 'completed';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onClose ?? () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text("Appointment Detail", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      children: [
                        _buildDetailsCard(dateStr, timeStr),
                        if (isCompleted) ...[
                          const SizedBox(height: 16),
                          _buildPrescriptionCard(),
                        ],
                        if (isCompleted || appointment.status == 'cancelled' || appointment.status == 'pending' || appointment.status == 'confirmed') ...[
                          const SizedBox(height: 16),
                          _buildStatusBanner(),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(String dateStr, String timeStr) {
    final doctorName = _doctor?.fullName ?? 'Doctor';
    final specialtyName = _doctor?.specialtyName ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctorName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                    const SizedBox(height: 2),
                    Text(specialtyName, style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
                  ],
                ),
              ),
              StatusChip(status: widget.appointment.status),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.calendar_today_rounded, dateStr),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.access_time_rounded, timeStr),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 18),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMain)),
      ],
    );
  }

  Widget _buildPrescriptionCard() {
    final hasNotes = widget.appointment.doctorNotes != null && widget.appointment.doctorNotes!.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: AppColors.accent.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.description_rounded, color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: 10),
              const Text("Prescription", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textMain)),
            ],
          ),
          const SizedBox(height: 14),
          hasNotes
              ? Text(widget.appointment.doctorNotes!, style: const TextStyle(fontSize: 15, color: AppColors.textMain, height: 1.6))
              : Text("No prescription available yet.", style: TextStyle(fontSize: 14, color: AppColors.textGrey, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final isPending = widget.appointment.status == 'pending';
    final isCompleted = widget.appointment.status == 'completed';
    final isCancelled = widget.appointment.status == 'cancelled';

    final Color color;
    final IconData icon;
    final String label;

    if (isCancelled) {
      color = AppColors.error;
      icon = Icons.cancel_rounded;
      label = 'Appointment Cancelled';
    } else if (isCompleted) {
      color = AppColors.accent;
      icon = Icons.check_circle_rounded;
      label = 'Examination Completed';
    } else if (isPending) {
      color = const Color(0xFFFFA726);
      icon = Icons.hourglass_top_rounded;
      label = "Waiting for doctor's confirmation";
    } else {
      color = AppColors.primaryBlue;
      icon = Icons.check_circle_rounded;
      label = 'Appointment Confirmed';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
