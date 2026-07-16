class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:3000/api';

  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String specialties = '$baseUrl/specialties';
  static const String doctors = '$baseUrl/doctors';
  static const String appointments = '$baseUrl/appointments';
  static const String users = '$baseUrl/auth/users';
}
