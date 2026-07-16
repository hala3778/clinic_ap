import 'package:clinic_app/core/constants/api_constants.dart';
import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/core/widgets/status_chip.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/clinic/data/models/appointment_model.dart';
import 'package:clinic_app/features/auth/data/models/user_model.dart';
import 'package:clinic_app/features/clinic/services/appointment_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final AppointmentModel appointment;
  final int doctorId;
  const AppointmentDetailScreen({super.key, required this.appointment, required this.doctorId});

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late String _currentStatus;
  String? _savedNotes;
  UserModel? _patient;
  bool _loadingPatient = true;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.appointment.status;
    _savedNotes = widget.appointment.doctorNotes;
    _loadPatient();
  }

  Future<void> _loadPatient() async {
    try {
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final data = await api.get('${ApiConstants.users}/${widget.appointment.patientId}', withAuth: true);
      if (!mounted) return;
      setState(() {
        _patient = UserModel.fromJson(data);
        _loadingPatient = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _patient = UserModel(id: widget.appointment.patientId, fullName: 'Patient', mail: '', role: 'patient');
        _loadingPatient = false;
      });
    }
  }

  bool get _isPending => _currentStatus == 'pending';
  bool get _isConfirmed => _currentStatus == 'confirmed';
  bool get _isDone => _currentStatus == 'completed' || _currentStatus == 'cancelled';

  void _showAcceptDialog() {
    final prescriptionCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: StatefulBuilder(
          builder: (context, setDialogState) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primaryBlue, size: 28),
                ),
                const SizedBox(height: 16),
                const Text("Accept Appointment?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                const SizedBox(height: 8),
                Text(
                  "After accepting, the status is locked. Write the prescription below.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: prescriptionCtrl,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14, color: AppColors.textMain),
                  decoration: InputDecoration(
                    hintText: 'Prescription (optional)',
                    hintStyle: TextStyle(color: AppColors.textGrey.withValues(alpha: 0.6)),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textGrey,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Go Back"),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            final notes = prescriptionCtrl.text.trim();
                            if (notes.isNotEmpty) {
                              _savedNotes = notes;
                            }
                            _updateStatus('confirmed', notes: notes.isNotEmpty ? notes : null);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Accept"),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.cancel_outlined, color: AppColors.error, size: 28),
              ),
              const SizedBox(height: 16),
              const Text("Cancel Appointment?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textMain)),
              const SizedBox(height: 8),
              Text(
                "This action cannot be undone. The patient will be notified of the cancellation.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textGrey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textGrey,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Go Back"),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _updateStatus('cancelled');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Yes, Cancel"),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatus(String status, {String? notes, String? customMessage}) async {
    try {
      final messenger = ScaffoldMessenger.of(context);
      final token = context.read<AuthProvider>().tokenValue;
      final api = ApiService(getToken: () => token);
      final appointmentService = AppointmentService(api);
      await appointmentService.updateStatus(
        widget.appointment.id,
        status,
        doctorNotes: notes,
      );
      setState(() => _currentStatus = status);
      messenger.showSnackBar(
        SnackBar(
          content: Text(customMessage ?? _statusMessage(status)),
          backgroundColor: AppColors.accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  String _statusMessage(String status) {
    switch (status) {
      case 'confirmed': return 'Appointment accepted successfully';
      case 'cancelled': return 'Appointment declined';
      case 'completed': return 'Examination marked as completed';
      default: return 'Status updated';
    }
  }

  @override
  Widget build(BuildContext context) {
    final patientName = _patient?.fullName ?? 'Patient';
    final dateStr = DateFormat('EEEE, MMMM dd, yyyy').format(widget.appointment.appointmentDate);
    final timeStr = DateFormat('hh:mm a').format(widget.appointment.appointmentDate);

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
                    onTap: () => Navigator.pop(context),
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
              child: _loadingPatient
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      children: [
                        _buildDetailsCard(patientName, dateStr, timeStr),
                        const SizedBox(height: 16),

                        if (_isPending) _buildPendingActions(),
                        if (_isConfirmed) _buildConfirmedSection(),
                        if (_isDone) ...[
                          _buildDoneBanner(),
                          if (_currentStatus == 'completed') ...[
                            const SizedBox(height: 16),
                            _buildPrescriptionDisplay(),
                          ],
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(String patientName, String dateStr, String timeStr) {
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
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_rounded, color: AppColors.accent, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Patient", style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                    const SizedBox(height: 2),
                    Text(patientName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                  ],
                ),
              ),
              StatusChip(status: _currentStatus),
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

  Widget _buildPendingActions() {
    return Container(
      width: double.infinity,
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
          const Text("Action Required", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textMain)),
          const SizedBox(height: 4),
          Text("Review this appointment request", style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _showAcceptDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.4)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_rounded, color: AppColors.primaryBlue, size: 22),
                        SizedBox(width: 8),
                        Text("Accept", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _showCancelDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cancel_rounded, color: AppColors.error, size: 22),
                        SizedBox(width: 8),
                        Text("Decline", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.error)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmedSection() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, color: AppColors.primaryBlue, size: 22),
              const SizedBox(width: 10),
              const Text("Appointment Confirmed", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
            ],
          ),
        ),
        if (_savedNotes != null && _savedNotes!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildPrescriptionDisplay(),
        ],
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _showCompleteDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 22),
                SizedBox(width: 8),
                Text("Mark as Completed", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.accent)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCompleteDialog() {
    final notesCtrl = TextEditingController(text: _savedNotes ?? '');
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: StatefulBuilder(
          builder: (context, setDialogState) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.medical_information_outlined, color: AppColors.accent, size: 28),
                ),
                const SizedBox(height: 16),
                const Text("Complete Examination?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                const SizedBox(height: 8),
                Text(
                  "Mark this appointment as completed. Update the prescription below.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: notesCtrl,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14, color: AppColors.textMain),
                  decoration: InputDecoration(
                    hintText: 'Prescription / Notes (optional)',
                    hintStyle: TextStyle(color: AppColors.textGrey.withValues(alpha: 0.6)),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textGrey,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Go Back"),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            final notes = notesCtrl.text.trim();
                            if (notes.isNotEmpty) {
                              _savedNotes = notes;
                            }
                            _updateStatus('completed', notes: notes.isNotEmpty ? notes : null);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Complete"),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneBanner() {
    final isCompleted = _currentStatus == 'completed';
    final color = isCompleted ? AppColors.accent : AppColors.error;
    final label = isCompleted ? 'Examination Completed' : 'Appointment Cancelled';
    final icon = isCompleted ? Icons.check_circle_rounded : Icons.cancel_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildPrescriptionDisplay() {
    final hasNotes = _savedNotes != null && _savedNotes!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.description_rounded, size: 22, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            const Expanded(
              child: Text("Prescription", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textMain)),
            ),
            GestureDetector(
              onTap: _showEditPrescriptionDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(hasNotes ? Icons.edit_rounded : Icons.add_rounded, size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 4),
                    Text(hasNotes ? "Edit" : "Add", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: hasNotes
              ? Text(_savedNotes!, style: const TextStyle(fontSize: 15, color: AppColors.textMain, height: 1.5))
              : Text("No prescription added yet.", style: TextStyle(fontSize: 14, color: AppColors.textGrey, fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }

  void _showEditPrescriptionDialog() {
    final notesCtrl = TextEditingController(text: _savedNotes ?? '');
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.edit_note_rounded, color: AppColors.primaryBlue, size: 28),
              ),
              const SizedBox(height: 16),
              const Text("Edit Prescription", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textMain)),
              const SizedBox(height: 8),
              Text(
                "Update the medical notes for this patient.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textGrey),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: notesCtrl,
                maxLines: 4,
                style: const TextStyle(fontSize: 14, color: AppColors.textMain),
                decoration: InputDecoration(
                  hintText: 'Prescription / Notes',
                  hintStyle: TextStyle(color: AppColors.textGrey.withValues(alpha: 0.6)),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textGrey,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Cancel"),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          final notes = notesCtrl.text.trim();
                          _savedNotes = notes.isNotEmpty ? notes : null;
                          _updateStatus(_currentStatus, notes: notes.isNotEmpty ? notes : null, customMessage: 'Prescription updated successfully');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Save"),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
