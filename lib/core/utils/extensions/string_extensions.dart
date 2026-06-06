extension StringExtensions on String {
  bool get isValidEmail {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+4').hasMatch(this);
  }

  String get capitalized {
    if (trim().isEmpty) {
      return this;
    }

    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String truncate(int maxLength) {
    if (length <= maxLength) {
      return this;
    }

    return '${substring(0, maxLength)}...';
  }
}
