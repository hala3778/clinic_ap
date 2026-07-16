/// Matches the `doctors` table (id, user_id, specialty_id, consultation_fee)
/// plus the joined fields the API returns from `users` and `specialties`.
class DoctorModel {
  final int id;
  final int specialtyId;
  final double consultationFee;
  final String fullName;
  final String mail;
  final String specialtyName;
  final String specialtyIcon;

  DoctorModel({
    required this.id,
    required this.specialtyId,
    required this.consultationFee,
    required this.fullName,
    required this.mail,
    required this.specialtyName,
    this.specialtyIcon = '',
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] as int,
      specialtyId: json['specialty_id'] as int,
      consultationFee: double.parse(json['consultation_fee'].toString()),
      fullName: json['full_name'] as String,
      mail: json['mail'] as String,
      specialtyName: json['specialty_name'] as String,
      specialtyIcon: (json['specialty_icon'] as String?) ?? '',
    );
  }
}
