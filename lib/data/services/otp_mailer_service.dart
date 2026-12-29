import 'dart:math';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class OtpMailerService {
  final String host;
  final int port;
  final String username;
  final String password;
  final String fromEmail;
  final String fromName;

  const OtpMailerService({
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.fromEmail,
    this.fromName = 'MOT Verification',
  });

  String generateOtp({int length = 6}) {
    final rng = Random.secure();
    final buffer = StringBuffer();
    for (int i = 0; i < length; i++) {
      buffer.write(rng.nextInt(10));
    }
    return buffer.toString();
  }

  Future<bool> sendOtp({
    required String toEmail,
    required String otp,
    int expiryMinutes = 5,
  }) async {
    final smtpServer = SmtpServer(
      host,
      port: port,
      username: username,
      password: password,
      ssl: port == 465,
    );

    final message = Message()
      ..from = Address(fromEmail, fromName)
      ..recipients.add(toEmail.trim())
      ..subject = 'Your MOT Verification Code'
      ..text = 'Your OTP is $otp. It expires in $expiryMinutes minutes.'
      ..html = '''
        <p>Your verification code is:</p>
        <h2 style="letter-spacing: 4px;">$otp</h2>
        <p>This code expires in $expiryMinutes minutes.</p>
      ''';

    try {
      await send(message, smtpServer);
      return true;
    } on MailerException {
      return false;
    }
  }
}