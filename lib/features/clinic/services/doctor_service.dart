import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../data/models/doctor_model.dart';

class DoctorService {
  final ApiService _api;
  DoctorService(this._api);

  /// GET /api/doctors  (optionally filtered by specialty)
  Future<List<DoctorModel>> fetchDoctors({int? specialtyId}) async {
    final url = specialtyId != null
        ? '${ApiConstants.doctors}?specialty_id=$specialtyId'
        : ApiConstants.doctors;

    final data = await _api.get(url) as List;
    return data.map((json) => DoctorModel.fromJson(json)).toList();
  }
}
