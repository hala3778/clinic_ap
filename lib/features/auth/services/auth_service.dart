import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../data/models/user_model.dart';

class AuthService {
  final ApiService _api;
  AuthService(this._api);

  /// POST /api/auth/login -> { token, user }
  Future<({String token, UserModel user})> login({
    required String mail,
    required String password,
  }) async {
    final data = await _api.post(ApiConstants.login, {
      'mail': mail,
      'password': password,
    });

    return (token: data['token'] as String, user: UserModel.fromJson(data['user']));
  }

  /// POST /api/auth/register -> { token, user }
  Future<({String token, UserModel user})> register({
    required String fullName,
    required String mail,
    required String password,
    required String role,
    int? specialtyId,
    double? consultationFee,
  }) async {
    final data = await _api.post(ApiConstants.register, {
      'full_name': fullName,
      'mail': mail,
      'password': password,
      'role': role,
      if (role == 'doctor') 'specialty_id': specialtyId,
      if (role == 'doctor') 'consultation_fee': consultationFee,
    });

    return (token: data['token'] as String, user: UserModel.fromJson(data['user']));
  }
}
