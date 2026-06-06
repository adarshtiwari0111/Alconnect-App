/// Hardcoded college email domain registry.
/// Add new colleges here as Origin expands.
abstract final class CollegeDomains {
  /// Maps college display name → valid email domains.
  static const Map<String, List<String>> _registry = {
    'MNIT Jaipur': ['mnit.ac.in'],
    'IIT Bombay': ['iitb.ac.in'],
    'IIT Delhi': ['iitd.ac.in'],
    'IIT Kanpur': ['iitk.ac.in'],
    'IIT Roorkee': ['iitr.ac.in'],
    'NIT Allahabad': ['mnnit.ac.in'],
    'NIT Trichy': ['nitt.edu'],
    'NIT Surathkal': ['nitk.edu.in'],
    'IIT Madras': ['iitm.ac.in'],
    'IIT Kharagpur': ['iitkgp.ac.in'],
    'IIT Hyderabad': ['iith.ac.in'],
    'BITS Pilani': ['pilani.bits-pilani.ac.in'],
    'BITS Goa': ['goa.bits-pilani.ac.in'],
    'BITS Hyderabad': ['hyderabad.bits-pilani.ac.in'],
    // Add more colleges here
  };

  /// Free/personal email providers — blocked for Recruiter role.
  static const List<String> _personalProviders = [
    'gmail.com',
    'yahoo.com',
    'hotmail.com',
    'outlook.com',
    'rediffmail.com',
    'ymail.com',
    'protonmail.com',
    'icloud.com',
  ];

  /// Returns true if the email is an MNIT institute address (@mnit.ac.in).
  static bool isMnitEmail(String email) {
    final domain = _extractDomain(email);
    return domain == 'mnit.ac.in';
  }

  /// Returns true if the email's domain is a known college domain.
  static bool isCollegeDomain(String email) {
    final domain = _extractDomain(email);
    return _registry.values.any((list) => list.contains(domain));
  }

  /// Returns true if the email is from a free/personal provider.
  static bool isPersonalEmail(String email) {
    final domain = _extractDomain(email);
    return _personalProviders.contains(domain);
  }

  /// Returns college name for the email domain, or null if unknown.
  static String? collegeForEmail(String email) {
    final domain = _extractDomain(email);
    for (final entry in _registry.entries) {
      if (entry.value.contains(domain)) return entry.key;
    }
    return null;
  }

  static String _extractDomain(String email) {
    final parts = email.trim().toLowerCase().split('@');
    return parts.length == 2 ? parts[1] : '';
  }

  /// All accepted college domains as a flat list (for display/debug).
  static List<String> get allDomains =>
      _registry.values.expand((list) => list).toList();
}
