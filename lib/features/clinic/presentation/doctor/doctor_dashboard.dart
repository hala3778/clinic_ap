import 'package:clinic_app/core/constants/api_constants.dart';
import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/appointment_tile.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/auth/presentation/login_screen.dart';
import 'package:clinic_app/features/clinic/data/models/appointment_model.dart';
import 'package:clinic_app/features/auth/data/models/user_model.dart';
import 'package:clinic_app/features/clinic/presentation/doctor/appointment_detail_screen.dart';
import 'package:clinic_app/features/clinic/services/appointment_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DoctorDashboard extends StatefulWidget {
  final String userName;
  final int doctorId;
  const DoctorDashboard({super.key, required this.userName, required this.doctorId});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  List<AppointmentModel> _appointments = [];
  final Map<int, UserModel> _patientCache = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final appointmentService = AppointmentService(api);

      final appointments = await appointmentService.fetchByDoctor(widget.doctorId);
      if (!mounted) return;

      setState(() {
        _appointments = appointments;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<UserModel> _getPatient(int patientId) async {
    if (_patientCache.containsKey(patientId)) return _patientCache[patientId]!;
    try {
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final data = await api.get('${ApiConstants.users}/$patientId', withAuth: true);
      final user = UserModel.fromJson(data);
      _patientCache[patientId] = user;
      return user;
    } catch (_) {
      return UserModel(id: patientId, fullName: 'Patient', mail: '', role: 'patient');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = _appointments.where((a) =>
        a.appointmentDate.year == now.year &&
        a.appointmentDate.month == now.month &&
        a.appointmentDate.day == now.day).toList();

    final upcoming = _appointments.where((a) =>
        a.appointmentDate.isAfter(now) &&
        !(a.appointmentDate.year == now.year && a.appointmentDate.month == now.month && a.appointmentDate.day == now.day)).toList();

    final pendingCount = _appointments.where((a) => a.status == 'pending').length;
    final confirmedCount = _appointments.where((a) => a.status == 'confirmed').length;
    final completedCount = _appointments.where((a) => a.status == 'completed').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.userName,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Manage your appointments",
                            style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          context.read<AuthProvider>().logout();
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                        },
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildStatBadge('$pendingCount', 'Pending'),
                      const SizedBox(width: 12),
                      _buildStatBadge('$confirmedCount', 'Confirmed'),
                      const SizedBox(width: 12),
                      _buildStatBadge('$completedCount', 'Completed'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      children: [
                        _buildSectionHeader("Today's Appointments", Icons.today_rounded, today.length),
                        if (today.isEmpty)
                          _buildEmptyCard("No appointments scheduled for today")
                        else
                          ...today.map((a) => _buildAppointmentItem(a)),

                        const SizedBox(height: 24),
                        _buildSectionHeader("Upcoming", Icons.schedule_rounded, upcoming.length),
                        if (upcoming.isEmpty)
                          _buildEmptyCard("No upcoming appointments")
                        else
                          ...upcoming.map((a) => _buildAppointmentItem(a)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textMain)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$count', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentItem(AppointmentModel appointment) {
    return FutureBuilder<UserModel>(
      future: _getPatient(appointment.patientId),
      builder: (context, snapshot) {
        final patientName = snapshot.data?.fullName ?? 'Patient';
        return AppointmentTile(
          appointment: appointment,
          subtitle: patientName,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AppointmentDetailScreen(
                  appointment: appointment,
                  doctorId: widget.doctorId,
                ),
              ),
            );
            _loadData();
          },
        );
      },
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.event_available_rounded, size: 40, color: AppColors.textGrey.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(fontSize: 14, color: AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String count, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.8))),
          ],
        ),
      ),
    );
  }
}
