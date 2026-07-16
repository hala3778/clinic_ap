/// Matches the `users` table: id, full_name, mail, password, role
class UserModel {
  final int id;
  final String fullName;
  final String mail;
  final String role;
  final int? doctorId;

  UserModel({
    required this.id,
    required this.fullName,
    required this.mail,
    required this.role,
    this.doctorId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      fullName: json['full_name'] as String,
      mail: json['mail'] as String,
      role: json['role'] as String,
      doctorId: json['doctor_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'mail': mail,
      'role': role,
      if (doctorId != null) 'doctor_id': doctorId,
    };
  }

  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';
}
