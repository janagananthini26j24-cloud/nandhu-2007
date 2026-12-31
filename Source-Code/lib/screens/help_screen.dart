import 'package:material_ui/material_ui.dart';

enum HelpLanguage {
  bilingual('Both'),
  english('English'),
  tamil('தமிழ்');

  const HelpLanguage(this.label);
  final String label;
}

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  HelpLanguage _language = HelpLanguage.bilingual;

  static const List<_HelpTopic> _topics = [
    _HelpTopic(
      icon: Icons.fingerprint_rounded,
      englishTitle: 'Aadhaar Enrollment & Address Update',
      tamilTitle: 'ஆதார் பதிவு மற்றும் முகவரி மாற்றம்',
      englishSteps: [
        'Keep your original Photo ID and Address Proof (electricity bill, bank passbook, or ration card) ready.',
        'For mobile number or biometric updates, book a slot at the nearest Aadhaar Seva Kendra.',
        'You can update your address online on the UIDAI portal if your mobile number is already linked.',
        'Save the 14-digit Update Request Number (URN) slip to track and download e-Aadhaar.',
      ],
      tamilSteps: [
        'உங்கள் அசல் அடையாள அட்டை மற்றும் முகவரி சான்றை (மின்சார கட்டண ரசீது, வங்கி பாஸ்புக் அல்லது ரேஷன் கார்டு) தயாராக வைத்திருக்கவும்.',
        'மொபைல் எண் அல்லது கைரேகை மாற்றத்திற்கு அருகிலுள்ள ஆதார் சேவை மையத்தில் நேரம் பதிவு செய்யவும்.',
        'மொபைல் எண் இணைக்கப்பட்டிருந்தால் UIDAI இணையதளத்தில் ஆன்லைன் மூலம் முகவரியை மாற்றலாம்.',
        'விண்ணப்ப நிலை அறியவும் e-ஆதார் பதிவிறக்கம் செய்யவும் 14 இலக்க URN ரசீதை பத்திரமாக வைத்திருக்கவும்.',
      ],
    ),
    _HelpTopic(
      icon: Icons.credit_card_rounded,
      englishTitle: 'PAN Card Application & Linking',
      tamilTitle: 'பான் கார்டு விண்ணப்பம் மற்றும் இணைப்பு',
      englishSteps: [
        'Use Form 49A to apply for a new PAN card or choose Correction for name and date-of-birth changes.',
        'Aadhaar e-KYC lets you verify online without sending physical paper forms.',
        'Keep two passport-size photos and Aadhaar ready before starting.',
        'Link your PAN with Aadhaar on the Income Tax portal to avoid penalties.',
      ],
      tamilSteps: [
        'புதிய பான் கார்டுக்கு படிவம் 49A-வையும், பெயர் அல்லது பிறந்த தேதி திருத்தத்திற்கு திருத்தப் படிவத்தையும் பயன்படுத்தவும்.',
        'ஆதார் e-KYC மூலம் காகிதப் படிவங்கள் இல்லாமல் ஆன்லைனிலேயே சரிபார்ப்பு செய்யலாம்.',
        'விண்ணப்பிக்கும் முன் 2 பாஸ்போர்ட் அளவு புகைப்படங்கள் மற்றும் ஆதார் அட்டையை தயாராக வைத்திருக்கவும்.',
        'அபராதத்தைத் தவிர்க்க வருமான வரி இணையதளத்தில் பான் கார்டை ஆதாருடன் இணைக்கவும்.',
      ],
    ),
    _HelpTopic(
      icon: Icons.travel_explore_rounded,
      englishTitle: 'Passport Application & Renewal',
      tamilTitle: 'பாஸ்போர்ட் விண்ணப்பம் மற்றும் புதுப்பித்தல்',
      englishSteps: [
        'Register on the Passport Seva portal, fill in your details, and pay the application fee online.',
        'Book a Passport Seva Kendra (PSK) appointment and carry original Aadhaar, PAN, and Birth Certificate.',
        'Complete biometric and document verification at the PSK counter.',
        'Stay available at your home address for local police verification before dispatch.',
      ],
      tamilSteps: [
        'பாஸ்போர்ட் சேவா இணையதளத்தில் பதிவு செய்து, விவரங்களை பூர்த்தி செய்து கட்டணத்தை ஆன்லைனில் செலுத்தவும்.',
        'பாஸ்போர்ட் சேவை மையத்தில் (PSK) நேரம் பெற்று அசல் ஆதார், பான் மற்றும் பிறப்புச் சான்றிதழை எடுத்துச் செல்லவும்.',
        'மையத்தில் கைரேகை மற்றும் ஆவண சரிபார்ப்பை முடிக்கவும்.',
        'பாஸ்போர்ட் அனுப்பப்படும் முன் காவல்துறை முகவரி சரிபார்ப்பிற்கு வீட்டில் இருக்கவும்.',
      ],
    ),
    _HelpTopic(
      icon: Icons.workspace_premium_outlined,
      englishTitle: 'Government Certificates (Birth, Income, Caste)',
      tamilTitle: 'அரசு சான்றிதழ்கள் (பிறப்பு, வருமானம், சாதி)',
      englishSteps: [
        'Apply online through the state e-District portal or visit your nearest e-Sevai / CSC center.',
        'Upload Aadhaar, residence proof, and supporting family or salary documents.',
        'Track your application using the acknowledgement number until officer approval.',
        'Download the QR-verified certificate PDF directly from e-District or DigiLocker.',
      ],
      tamilSteps: [
        'மாநில e-District இணையதளம் அல்லது அருகிலுள்ள இ-சேவை (e-Sevai) மையம் மூலம் ஆன்லைனில் விண்ணப்பிக்கவும்.',
        'ஆதார், முகவரி சான்று மற்றும் வருமானம் அல்லது குடும்ப ஆவணங்களைப் பதிவேற்றவும்.',
        'அதிகாரி ஒப்புதல் அளிக்கும் வரை ஒப்புகை எண் மூலம் விண்ணப்ப நிலையைப் பார்க்கவும்.',
        'ஒப்புதல் பெற்றதும் QR குறியீடு கொண்ட சான்றிதழை e-District அல்லது DigiLocker-ல் பதிவிறக்கம் செய்யவும்.',
      ],
    ),
    _HelpTopic(
      icon: Icons.tips_and_updates_outlined,
      englishTitle: 'Quick Preparation Checklist',
      tamilTitle: 'விண்ணப்பிக்கும் முன் கவனிக்க வேண்டியவை',
      englishSteps: [
        'Use Civora’s Document Checklist before visiting any office so no original is missed.',
        'Carry both original documents and two sets of self-attested photocopies.',
        'Set a due date in Civora to receive timely local task reminders.',
      ],
      tamilSteps: [
        'எந்த அரசு அலுவலகத்திற்கும் செல்லும் முன் Civora ஆவணப் பட்டியலைச் சரிபார்த்து அசல் ஆவணங்களை எடுத்துச் செல்லவும்.',
        'அசல் ஆவணங்களுடன் சுய கையொப்பமிட்ட 2 நகல்களையும் (Xerox) வைத்திருக்கவும்.',
        'நினைவூட்டல்கள் பெற Civora-வில் காலக்கெடு தேதியை (Due Date) பதிவு செய்யவும்.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Help & Guidance',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Simple Guide in English & தமிழ்',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Understand government procedures step by step in your preferred language.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<HelpLanguage>(
                    segments: HelpLanguage.values
                        .map(
                          (lang) => ButtonSegment<HelpLanguage>(
                            value: lang,
                            label: Text(lang.label),
                          ),
                        )
                        .toList(),
                    selected: {_language},
                    onSelectionChanged: (val) {
                      setState(() => _language = val.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ..._topics.map((topic) {
            final showEnglish =
                _language == HelpLanguage.bilingual ||
                _language == HelpLanguage.english;
            final showTamil =
                _language == HelpLanguage.bilingual ||
                _language == HelpLanguage.tamil;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            topic.icon,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showEnglish)
                                Text(
                                  topic.englishTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (showTamil)
                                Text(
                                  topic.tamilTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (showEnglish) ...[
                      const SizedBox(height: 12),
                      if (_language == HelpLanguage.bilingual)
                        Text(
                          'English',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const SizedBox(height: 4),
                      ..._buildNumberedList(
                        topic.englishSteps,
                        theme,
                        scheme,
                      ),
                    ],
                    if (showTamil) ...[
                      const SizedBox(height: 12),
                      if (_language == HelpLanguage.bilingual)
                        Text(
                          'தமிழ்',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const SizedBox(height: 4),
                      ..._buildNumberedList(
                        topic.tamilSteps,
                        theme,
                        scheme,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Widget> _buildNumberedList(
    List<String> items,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    return [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${i + 1}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  items[i],
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        ),
    ];
  }
}

class _HelpTopic {
  const _HelpTopic({
    required this.icon,
    required this.englishTitle,
    required this.tamilTitle,
    required this.englishSteps,
    required this.tamilSteps,
  });

  final IconData icon;
  final String englishTitle;
  final String tamilTitle;
  final List<String> englishSteps;
  final List<String> tamilSteps;
}
