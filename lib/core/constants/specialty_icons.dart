import 'package:flutter/material.dart';

class SpecialtyIcons {
  SpecialtyIcons._();

  static final Map<String, IconData> _map = {
    'favorite_rounded': Icons.favorite_rounded,
    'child_care_rounded': Icons.child_care_rounded,
    'medical_services_rounded': Icons.medical_services_rounded,
    'spa_rounded': Icons.spa_rounded,
    'person_rounded': Icons.person_rounded,
    'accessibility_new_rounded': Icons.accessibility_new_rounded,
    'local_hospital_rounded': Icons.local_hospital_rounded,
    'healing_rounded': Icons.healing_rounded,
    'psychology_rounded': Icons.psychology_rounded,
    'visibility_rounded': Icons.visibility_rounded,
    'monitor_heart_rounded': Icons.monitor_heart_rounded,
    'vaccines_rounded': Icons.vaccines_rounded,
  };

  static IconData get(String iconName) {
    return _map[iconName] ?? Icons.local_hospital_rounded;
  }
}
