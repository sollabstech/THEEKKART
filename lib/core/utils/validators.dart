/// Form field validators. Return `null` when valid, otherwise an error string.
class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Name is required';
    if (v.length < 2) return 'Please enter your full name';
    if (!RegExp(r"^[a-zA-Z .'-]+$").hasMatch(v)) {
      return 'Name can only contain letters';
    }
    return null;
  }

  /// Indian 10-digit mobile number (without country code).
  static String? mobile(String? value) {
    final v = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    if (v.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null; // email is optional across the app
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? pincode(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'PIN code is required';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Enter a valid 6-digit PIN code';
    return null;
  }

  static String? otp(String? value) {
    final v = (value ?? '').trim();
    if (v.length != 6) return 'Enter the 6-digit code';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Code must be numbers only';
    return null;
  }

  static String? addressLine(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Address is required';
    if (v.length < 8) return 'Please enter a complete address';
    return null;
  }
}
