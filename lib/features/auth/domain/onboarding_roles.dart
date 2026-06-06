/// Signup role options — must match backend `REQUIRED_ROLES`.
abstract final class OnboardingRoles {
  static const allowed = [
    'STUDENT',
    'ADMIN',
    'FACULTY',
    'ALUMNI',
    'ADMINISTRATIVE',
    'RECRUITER',
  ];

  static String displayLabel(String roleName) {
    switch (roleName.trim().toUpperCase()) {
      case 'STUDENT':
        return 'Student';
      case 'ADMIN':
        return 'Admin';
      case 'FACULTY':
        return 'Faculty';
      case 'ALUMNI':
        return 'Alumni';
      case 'ADMINISTRATIVE':
        return 'Administrative';
      case 'RECRUITER':
        return 'Recruiter';
      default:
        return roleName;
    }
  }

  static List<Map<String, dynamic>> filterAndOrder(
    List<Map<String, dynamic>> fromApi,
  ) {
    final byName = <String, Map<String, dynamic>>{};
    for (final role in fromApi) {
      final name = role['name']?.toString().trim();
      if (name == null || name.isEmpty) continue;
      byName[name.toUpperCase()] = role;
    }

    return [
      for (final name in allowed)
        if (byName.containsKey(name)) byName[name]!,
    ];
  }
}
