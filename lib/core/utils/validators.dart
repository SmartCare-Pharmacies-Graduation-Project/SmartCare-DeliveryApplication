/// Mirrors the backend's password and email rules.
abstract final class Validators {
  static String? required(String? v) =>
      (v ?? '').trim().isEmpty ? 'الحقل ده مطلوب' : null;

  static String? email(String? v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
      ? null
      : 'اكتب بريد إلكتروني صحيح';

  static String? newPassword(String? v) {
    final p = v ?? '';
    final strong =
        p.length >= 12 &&
        !p.contains(' ') &&
        RegExp('[A-Z]').hasMatch(p) &&
        RegExp('[a-z]').hasMatch(p) &&
        RegExp('[0-9]').hasMatch(p) &&
        RegExp('[^a-zA-Z0-9]').hasMatch(p);
    return strong
        ? null
        : '١٢ حرف على الأقل، فيها كبير وصغير ورقم ورمز، من غير مسافات';
  }
}
