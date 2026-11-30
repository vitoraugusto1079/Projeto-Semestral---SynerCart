import 'dart:io';

Future<void> launchPreFilledEmail({
  required String toEmail,
  required String subject,
  required String body,
  bool openInGmailWeb = false,
}) async {
  final encodedTo = Uri.encodeComponent(toEmail.trim());
  final encodedSubject = Uri.encodeComponent(subject);
  final encodedBody = Uri.encodeComponent(body);

  final targetUrl = openInGmailWeb
      ? 'https://mail.google.com/mail/?view=cm&fs=1&to=$encodedTo&su=$encodedSubject&body=$encodedBody'
      : 'mailto:${toEmail.trim()}?subject=$encodedSubject&body=$encodedBody';

  try {
    if (Platform.isWindows) {
      await Process.run('rundll32', ['url.dll,FileProtocolHandler', targetUrl]);
    } else if (Platform.isMacOS) {
      await Process.run('open', [targetUrl]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', [targetUrl]);
    }
  } catch (_) {}
}
