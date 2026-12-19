import 'input_type.dart';

/// Clearly labeled synthetic demo samples for exploring the submission UI.
///
/// All addresses, phone-like codes, and domains use reserved non-real values
/// (`.example` / `.invalid`) so no real brand or person is targeted.
class SampleMessage {
  const SampleMessage({
    required this.id,
    required this.title,
    required this.preview,
    required this.inputType,
    this.text = '',
    this.emailSender = '',
    this.emailSubject = '',
    this.emailBody = '',
    this.companyName = '',
    this.recruiterEmail = '',
    this.offerDetails = '',
    this.suspiciousUrl = '',
  });

  final String id;
  final String title;
  final String preview;
  final SubmissionInputType inputType;

  final String text;
  final String emailSender;
  final String emailSubject;
  final String emailBody;
  final String companyName;
  final String recruiterEmail;
  final String offerDetails;
  final String suspiciousUrl;
}

const List<SampleMessage> kSyntheticSampleMessages = [
  SampleMessage(
    id: 'sample_sms',
    title: 'Urgent delivery fee SMS',
    preview: 'Synthetic parcel hold notice asking for a small redelivery fee.',
    inputType: SubmissionInputType.sms,
    text:
        '[DEMO] Parcel #DEMO-4821 could not be delivered due to an incomplete '
        'address. Confirm details within 12 hours at parcel-check.example/demo '
        'to avoid return fees.',
  ),
  SampleMessage(
    id: 'sample_whatsapp',
    title: 'Part-time task chat forward',
    preview: 'Synthetic messaging invite promising daily payouts for ratings.',
    inputType: SubmissionInputType.whatsapp,
    text:
        '[DEMO] Hello! Our HR desk is hiring remote reviewers for 20 minutes '
        'a day. Earn INR 2,500 daily with zero experience. Reply YES to join '
        'our onboarding group and activate your demo wallet.',
  ),
  SampleMessage(
    id: 'sample_email',
    title: 'Account verification email',
    preview: 'Synthetic security alert with mismatched sender domain.',
    inputType: SubmissionInputType.email,
    emailSender: 'security-alerts@account-verify-demo.example',
    emailSubject: 'Action Required: Confirm your payroll profile today',
    emailBody:
        '[DEMO] We detected an unusual sign-in on your employee portal. '
        'Verify your account before 6:00 PM today at '
        'https://portal-verify-demo.example/reset to avoid temporary access '
        'suspension.',
  ),
  SampleMessage(
    id: 'sample_job',
    title: 'Upfront fee job offer',
    preview: 'Synthetic remote internship asking for a refundable kit deposit.',
    inputType: SubmissionInputType.jobOffer,
    companyName: 'Northstar Sample Tech (Synthetic)',
    recruiterEmail: 'hiring.desk@northstar-careers-demo.example',
    offerDetails:
        '[DEMO] Congratulations, you are shortlisted for a remote Data Analyst '
        'role without an interview. Please transfer a refundable laptop '
        'security deposit of INR 4,500 before receiving the official contract.',
  ),
  SampleMessage(
    id: 'sample_link',
    title: 'Lookalike login URL',
    preview: 'Synthetic non-clickable URL using a deceptive subdomain pattern.',
    inputType: SubmissionInputType.suspiciousLink,
    suspiciousUrl: 'https://secure-login.bank-portal-verify.example/auth/demo',
  ),
];
