import 'package:web/web.dart' as web;

Future<void> launchPreFilledEmail({
  required String toEmail,
  required String subject,
  required String body,
  bool openInGmailWeb = false,
}) async {
  final encodedTo = Uri.encodeComponent(toEmail.trim());
  final encodedSubject = Uri.encodeComponent(subject);
  final encodedBody = Uri.encodeComponent(body);

  if (openInGmailWeb) {
    final gmailUrl =
        'https://mail.google.com/mail/?view=cm&fs=1&to=$encodedTo&su=$encodedSubject&body=$encodedBody';
    web.window.open(gmailUrl, '_blank');
  } else {
    final mailtoUrl =
        'mailto:${toEmail.trim()}?subject=$encodedSubject&body=$encodedBody';
    web.window.open(mailtoUrl, '_self');
  }
}
