import '../../../../core/widgets/app_dialog.dart';

/// A one-shot message. Each instance is shown once by the shell.
class Notice {
  Notice(this.tone, this.title, this.message);

  Notice.error(String message) : this(DialogTone.error, 'تنبيه', message);

  final DialogTone tone;
  final String title;
  final String message;
}
