/// MNIT-only eligibility rules for signup and profile updates.
abstract final class MnitEligibility {
  static const String mnitSchoolName = 'MNIT Jaipur';

  static const List<String> _mnitSchoolAliases = [
    'mnit jaipur',
    'malaviya national institute of technology',
    'malaviya national institute of technology jaipur',
    'mnit',
  ];

  static String normalizeRole(String role) {
    final r = role.trim().toUpperCase();
    if (r == 'ALUMNI') return 'ALUMNI';
    return r;
  }

  static bool isMnitEmail(String email) {
    final parts = email.trim().toLowerCase().split('@');
    return parts.length == 2 && parts[1] == 'mnit.ac.in';
  }

  static bool isMnitSchool(String school) {
    final normalized = school.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return _mnitSchoolAliases.any(
      (alias) => normalized == alias || normalized.contains(alias),
    );
  }

  static bool isStudentRole(String role) =>
      normalizeRole(role) == 'STUDENT';

  static bool isAlumniRole(String role) {
    final r = normalizeRole(role);
    return r == 'ALUMNI';
  }

  static bool isFacultyRole(String role) =>
      normalizeRole(role) == 'FACULTY';

  static bool requiresMnitEmail(String role) =>
      isStudentRole(role) || isFacultyRole(role);

  static bool requiresMnitEducation(String role) =>
      isStudentRole(role) || isAlumniRole(role);

  /// Parses graduation / batch end year from endYear string or batchEnd int.
  static int? parseEndYear({String? endYear, int? batchEnd}) {
    if (batchEnd != null && batchEnd > 0) return batchEnd;

    final raw = (endYear ?? '').trim();
    if (raw.isEmpty) return null;

    final rangeMatch = RegExp(r'(\d{4})\s*[–\-]\s*(\d{4})').firstMatch(raw);
    if (rangeMatch != null) {
      return int.tryParse(rangeMatch.group(2)!);
    }

    final years = RegExp(r'\d{4}')
        .allMatches(raw)
        .map((m) => int.tryParse(m.group(0)!))
        .whereType<int>()
        .toList();
    if (years.isEmpty) return null;
    return years.last;
  }

  /// Returns an error message, or null if valid.
  static String? validateMnitEducationForRole(
    String role, {
    String school = mnitSchoolName,
    String? endYear,
    int? batchEnd,
    String? degree,
    String? fieldOfStudy,
  }) {
    if (!requiresMnitEducation(role)) return null;

    if ((degree ?? '').trim().isEmpty || (fieldOfStudy ?? '').trim().isEmpty) {
      return 'Degree and specialization are required.';
    }

    if (!isMnitSchool(school)) {
      return 'Education must be from MNIT Jaipur.';
    }

    final end = parseEndYear(endYear: endYear, batchEnd: batchEnd);
    if (end == null) {
      return 'Batch end year is required.';
    }

    if (isAlumniRole(role)) {
      final currentYear = DateTime.now().year;
      if (end >= currentYear) {
        return 'Alumni must have graduated. Batch end year must be before $currentYear.';
      }
    }

    return null;
  }
}
