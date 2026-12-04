import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

Future<void> sendEmailOTP(String toEmail, int otp) async {
  // Your Gmail credentials (use App Password)
  String username = 'kishanskadam4@gmail.com';
  String password = 'ojgy leww zsjd lxpb'; // Generate this in Gmail

  final smtpServer = gmail(username, password);

  final message = Message()
    ..from = Address(username, 'Healthly App')
    ..recipients.add(toEmail)
    ..subject = 'Your Healthly OTP'
    ..text = 'Your OTP is $otp. Please do not share it with anyone.';

  try {
    final sendReport = await send(message, smtpServer);
    print('OTP sent: ' + sendReport.toString());
  } catch (e) {
    print('Failed to send OTP: $e');
  }
}
