/// Matches the `appointments` table:
/// id, patient_id, doctor_id, appointment_date, status, doctor_notes
class AppointmentModel {
  final int id;
  final int patientId;
  final int doctorId;
  final DateTime appointmentDate;
  final String status;
  final String? doctorNotes;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.status,
    this.doctorNotes,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] as int,
      patientId: json['patient_id'] as int,
      doctorId: json['doctor_id'] as int,
      appointmentDate: DateTime.parse(json['appointment_date'] as String).toLocal(),
      status: json['status'] as String,
      doctorNotes: json['doctor_notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toUtc().toIso8601String(),
    };
  }
}
