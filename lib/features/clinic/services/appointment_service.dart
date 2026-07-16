import 'package:clinic_app/core/constants/api_constants.dart';
import 'package:clinic_app/core/network/api_service.dart';
import '../data/models/appointment_model.dart';

class AppointmentService {
  final ApiService _api;
  AppointmentService(this._api);

  Future<List<AppointmentModel>> fetchByPatient(int patientId) async {
    final data = await _api.get('${ApiConstants.appointments}?patient_id=$patientId', withAuth: true) as List;
    return data.map((json) => AppointmentModel.fromJson(json)).toList();
  }

  Future<List<AppointmentModel>> fetchByDoctor(int doctorId) async {
    final data = await _api.get('${ApiConstants.appointments}?doctor_id=$doctorId', withAuth: true) as List;
    return data.map((json) => AppointmentModel.fromJson(json)).toList();
  }

  Future<AppointmentModel> create({
    required int patientId,
    required int doctorId,
    required DateTime appointmentDate,
  }) async {
    final data = await _api.post(ApiConstants.appointments, {
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toUtc().toIso8601String(),
    }, withAuth: true);
    return AppointmentModel.fromJson(data);
  }

  Future<AppointmentModel> updateStatus(
    int appointmentId,
    String status, {
    String? doctorNotes,
  }) async {
    final body = <String, dynamic>{
      'status': status,
    };
    if (doctorNotes != null) body['doctor_notes'] = doctorNotes;
    final data = await _api.put('${ApiConstants.appointments}/$appointmentId', body, withAuth: true);
    return AppointmentModel.fromJson(data);
  }
}
