String? validateNotEmpty(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName tidak boleh kosong';
  }
  return null;
}

String? validateNim(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'NIM tidak boleh kosong';
  }
  if (value.length < 5) {
    return 'NIM terlalu pendek';
  }
  return null;
}
