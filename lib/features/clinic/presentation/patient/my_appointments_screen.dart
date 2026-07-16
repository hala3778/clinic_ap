import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/appointment_tile.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/clinic/data/models/appointment_model.dart';
import 'package:clinic_app/features/clinic/data/models/doctor_model.dart';
import 'package:clinic_app/features/clinic/services/appointment_service.dart';
import 'package:clinic_app/features/clinic/services/doctor_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyAppointmentsScreen extends StatefulWidget {
  final int patientId;
  final ValueChanged<AppointmentModel> onViewAppointment;
  const MyAppointmentsScreen({super.key, required this.patientId, required this.onViewAppointment});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<AppointmentModel> _appointments = [];
  List<DoctorModel> _doctors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final appointmentService = AppointmentService(api);
      final doctorService = DoctorService(api);

      final results = await Future.wait<dynamic>([
        appointmentService.fetchByPatient(widget.patientId),
        doctorService.fetchDoctors(),
      ]);

      if (!mounted) return;
      setState(() {
        _appointments = results[0] as List<AppointmentModel>;
        _doctors = results[1] as List<DoctorModel>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  DoctorModel? _findDoctor(int doctorId) {
    try {
      return _doctors.firstWhere((d) => d.id == doctorId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = _appointments.where((a) => a.appointmentDate.isAfter(now) && a.status != 'cancelled' && a.status != 'completed').toList();
    final past = _appointments.where((a) => a.status == 'cancelled' || a.status == 'completed' || a.appointmentDate.isBefore(now)).toList();

    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "My Appointments",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 16),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  tabs: const [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Past'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildList(upcoming, "No upcoming appointments"),
                      _buildList(past, "No past appointments"),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List appointments, String emptyMessage) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_rounded, size: 64, color: AppColors.textGrey.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(emptyMessage, style: const TextStyle(fontSize: 16, color: AppColors.textGrey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        final doctor = _findDoctor(appointment.doctorId);
        return AppointmentTile(
          appointment: appointment,
          subtitle: doctor?.fullName ?? 'Doctor',
          onTap: () => widget.onViewAppointment(appointment),
        );
      },
    );
  }
}
