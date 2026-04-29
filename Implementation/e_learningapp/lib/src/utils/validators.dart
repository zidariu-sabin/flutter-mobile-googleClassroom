String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return 'Email is required.';
  }
  if (!email.contains('@') || !email.contains('.')) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? validateRequired(String? value, String label) {
  if ((value ?? '').trim().isEmpty) {
    return '$label is required.';
  }
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').isEmpty) {
    return 'Password is required.';
  }
  if ((value ?? '').length < 6) {
    return 'Password must be at least 6 characters.';
  }
  return null;
}
