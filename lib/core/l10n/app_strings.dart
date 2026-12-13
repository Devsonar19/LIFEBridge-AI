/// Bilingual (English / Hindi) UI string catalog matching the LIFEBridge AI Design System.
class AppStrings {
  const AppStrings._(this.isHindi);

  final bool isHindi;

  factory AppStrings.ofLocale(String localeCode) =>
      AppStrings._(localeCode == 'hi');

  String get appName => 'LIFEBridge AI';
  String get tagline => isHindi
      ? 'वास्तविक संकटों को सटीक कार्रवाई में बदलें'
      : 'Turning Real-World Crises into Structured Action';

  String get heroTitle => isHindi
      ? 'आपातकाल को स्पष्ट कार्य योजना में बदलें।'
      : 'Turn chaos into a clear action plan.';
  String get heroSubtitle => isHindi
      ? 'टेक्स्ट, फोटो या वॉइस से स्थिति बताएं। LIFEBridge AI तुरंत ट्रायज, खतरे की पहचान और सत्यापित हेल्पलाइन प्रदान करता है।'
      : 'Share what is happening by text, photo, or voice. LIFEBridge AI structures immediate triage, hazard detection, and verified local helplines.';

  String get inputHint => isHindi
      ? 'अंग्रेज़ी या हिंदी में आपातकालीन स्थिति का वर्णन करें...'
      : 'Describe the emergency in English or Hindi...';

  String get addPhoto => isHindi ? 'फ़ोटो जोड़ें' : 'Add Photo';
  String get recordVoice => isHindi ? 'वॉइस नोट' : 'Voice Note';
  String get stopVoice => isHindi ? 'रिकॉर्डिंग रोकें' : 'Stop';
  String get uploadAudio => isHindi ? 'ऑडियो फ़ाइल' : 'Audio File';
  String get attachGps => isHindi ? 'GPS जोड़ें' : 'Attach GPS';
  String get analyzeCrisis =>
      isHindi ? 'संकट का विश्लेषण करें' : 'Analyze Crisis';

  String get demoStripTitle =>
      isHindi ? 'डेमो परिदृश्य आज़माएं' : 'Try a Demo Scenario';
  String get demoStripHint => isHindi
      ? 'सैंपल रिपोर्ट लोड करने के लिए चुनें'
      : 'Click a scenario to load sample report';

  String get safetyFooter => isHindi
      ? 'AI केवल सहायता करता है। जानलेवा आपातकाल में तुरंत 112 पर कॉल करें।'
      : 'AI assists triage. In life-threatening emergencies, call 112 immediately.';

  String get emptyInputWarning => isHindi
      ? 'कृपया स्थिति लिखें, फ़ोटो या वॉइस नोट जोड़ें।'
      : 'Please enter details, attach a photo, or record a voice note first.';

  String get analyzingStep1 => isHindi
      ? 'मल्टीमॉडल इनपुट सुरक्षित रूप से तैयार किया जा रहा है...'
      : 'Preparing multimodal emergency context...';
  String get analyzingStep2 => isHindi
      ? 'Gemini AI खतरों और तात्कालिकता का विश्लेषण कर रहा है...'
      : 'Running Gemini multimodal hazard & urgency triage...';
  String get analyzingStep3 => isHindi
      ? 'सत्यापित भारतीय आपातकालीन हेल्पलाइन मिलाई जा रही हैं...'
      : 'Matching verified Indian emergency helplines...';

  String get call112Banner => isHindi
      ? '112 पर कॉल करें — राष्ट्रीय आपातकाल'
      : 'Call 112 — National Emergency';
  String get callNow => isHindi ? 'कॉल' : 'Call';
  String get copyNumber => isHindi ? 'कॉपी करें' : 'Copy';
  String get copiedToast =>
      isHindi ? 'क्लिपबोर्ड पर कॉपी किया गया' : 'Copied to clipboard';

  String get aiAssistedTag =>
      isHindi ? 'AI-सहायता प्राप्त ट्रायज' : 'AI-Assisted Triage';
  String get aiDisclaimerPill => isHindi
      ? 'AI-सहायता प्राप्त ट्रायज — अधिकारियों से पुष्टि करें'
      : 'AI-Assisted Triage — Verify with Authorities';
  String get userReportedHeader =>
      isHindi ? 'उपयोगकर्ता द्वारा दी गई जानकारी' : 'User-Reported Details';
  String get visualFindingsHeader =>
      isHindi ? 'AI दृश्य निष्कर्ष' : 'AI Visual Findings';
  String get visualFindingsCaption => isHindi
      ? 'असत्यापित — अपलोड की गई छवि से पहचाना गया'
      : 'Unverified — detected from uploaded image';
  String hazardsCount(int count) =>
      isHindi ? '$count खतरे' : '$count ${count == 1 ? 'Hazard' : 'Hazards'}';

  String get actionPlanTitle =>
      isHindi ? 'तत्काल कार्य योजना' : 'Immediate Action Plan';
  String get doImmediately => isHindi ? 'तुरंत करें (Do Now)' : 'Do Now';
  String get avoidSteps => isHindi ? 'इनसे बचें (Avoid)' : 'Avoid';

  String get missingInfoTitle => isHindi
      ? 'क्या जानकारी अधूरी है? संदर्भ जोड़ें:'
      : "What's Missing? Add quick context:";
  String get clarificationHint =>
      isHindi ? 'अतिरिक्त विवरण लिखें...' : 'Add clarifying detail...';
  String get updateAnalysis =>
      isHindi ? 'विश्लेषण अपडेट करें' : 'Update Analysis';

  String get verifiedResourcesTitle =>
      isHindi ? 'सत्यापित हेल्पलाइन' : 'Verified Helplines';
  String get verifiedBadge => isHindi ? 'सत्यापित' : 'Verified';
  String get nearbyMapsTitle =>
      isHindi ? 'Google Maps पर नज़दीकी सहायता' : 'Find Nearby on Google Maps';

  String get generateSitRep =>
      isHindi ? 'स्थिति रिपोर्ट साझा करें' : 'Share Situation Report';
  String get newReport => isHindi ? 'नई रिपोर्ट' : 'New Report';
  String get backToIntakeTooltip =>
      isHindi ? 'संकट इनपुट पर वापस जाएं' : 'Back to Crisis Intake';

  String get navOverview => isHindi ? 'सारांश और दृश्य' : 'Overview & Visuals';
  String get navActionPlan => isHindi ? 'कार्य योजना' : 'Action Plan';
  String get navHelplines =>
      isHindi ? 'सत्यापित हेल्पलाइन' : 'Verified Helplines';
  String get navSitRep => isHindi ? 'स्थिति रिपोर्ट' : 'Situation Report';
  String get quickSosLabel =>
      isHindi ? 'त्वरित आपातकालीन कॉल' : 'Quick Emergency Dial';

  // Bilingual Accessibility / Semantics strings
  String get homeButtonLabel => isHindi
      ? 'LIFEBridge AI मुख्य पृष्ठ पर जाएं'
      : 'Go to LIFEBridge AI home';
  String get switchToLightLabel => isHindi
      ? 'साफ़ सफ़ेद लाइट थीम पर जाएं'
      : 'Switch to Clean White light theme';
  String get switchToDarkLabel =>
      isHindi ? 'डीप डार्क थीम पर जाएं' : 'Switch to Deep Dark theme';
  String get lightModeTooltip => isHindi ? 'लाइट मोड' : 'Light mode';
  String get darkModeTooltip => isHindi ? 'डार्क मोड' : 'Dark mode';
  String get switchLanguageLabel =>
      isHindi ? 'भाषा अंग्रेज़ी में बदलें' : 'Switch language to Hindi';
  String urgencySemantic(String label) =>
      isHindi ? 'तात्कालिकता स्तर: $label' : 'Urgency level: $label';
  String deleteIncidentLabel(String title) =>
      isHindi ? '$title हटाएं' : 'Delete $title';
  String get removeImageLabel =>
      isHindi ? 'फ़ोटो हटाएं' : 'Remove uploaded photo';
  String removeAttachmentLabel(String item) =>
      isHindi ? '$item हटाएं' : 'Remove $item';
  String get uploadedPhotoSemantic =>
      isHindi ? 'अपलोड की गई संकट फ़ोटो' : 'Uploaded emergency photo preview';
  String get closeSitRepLabel =>
      isHindi ? 'स्थिति रिपोर्ट बंद करें' : 'Close Situation Report';
  String findOnMapsLabel(String query) =>
      isHindi ? 'Google Maps पर $query खोजें' : 'Find $query on Google Maps';
  String get loadingProgressLabel => isHindi
      ? 'आपातकालीन विश्लेषण प्रगति पर है'
      : 'Emergency triage analysis in progress';

  String get sitRepTitle =>
      isHindi ? 'स्थिति रिपोर्ट (SitRep)' : 'Situation Report (SitRep)';
  String get copyWhatsApp =>
      isHindi ? 'WhatsApp / SMS के लिए कॉपी करें' : 'Copy for WhatsApp / SMS';
  String get exportPdf => isHindi ? 'PDF डाउनलोड / प्रिंट' : 'Export PDF';

  String get historyTitle => isHindi ? 'हाल की घटनाएं' : 'Recent Reports';
  String get historyEmpty =>
      isHindi ? 'अभी कोई सहेजी गई घटना नहीं है।' : 'No saved incidents yet.';
  String get clearHistory => isHindi ? 'साफ़ करें' : 'Clear All';

  String get offlineFallbackTitle => isHindi
      ? 'AI विश्लेषण उपलब्ध नहीं — सुरक्षित आपातकालीन मोड'
      : 'AI Analysis Unavailable — Safe Emergency Fallback';
  String get offlineFallbackBody => isHindi
      ? 'कनेक्शन या API कुंजी की समस्या के कारण AI ट्राइएज पूरा नहीं हो सका। तुरंत सहायता के लिए नीचे दिए गए सत्यापित राष्ट्रीय नंबरों का उपयोग करें।'
      : 'AI triage could not complete due to connectivity or configuration. Use the verified official emergency numbers below immediately.';
  String get retry => isHindi ? 'पुनः प्रयास करें' : 'Retry';
  String get backToIntake => isHindi ? 'वापस जाएं' : 'Back to Intake';

  String get locationLabel => isHindi ? 'स्थान' : 'Location';
  String get peopleLabel => isHindi ? 'प्रभावित लोग' : 'People Affected';
  String get hazardsLabel => isHindi ? 'प्रमुख खतरे' : 'Primary Hazards';
  String get confidenceLabel => isHindi ? 'विश्वसनीयता नोट' : 'Confidence Note';

  String get audioRecorded =>
      isHindi ? 'वॉइस नोट संलग्न' : 'Voice note recorded';
  String get gpsAttached => isHindi ? 'GPS संलग्न' : 'GPS Attached';
  String get gpsFetching =>
      isHindi ? 'लोकेशन प्राप्त हो रही है...' : 'Locating...';

  // Step-by-step AI follow-up chat strings
  String get navChat => isHindi ? 'AI चैट सहायता' : 'AI Step Guide';
  String get chatTitle =>
      isHindi ? 'संदर्भित AI सहायता चैट' : 'Step-by-Step AI Guide';
  String get chatContextPrefix =>
      isHindi ? 'सक्रिय संकट संदर्भ:' : 'Active crisis context:';
  String get chatDisclaimer => isHindi
      ? 'AI मार्गदर्शन केवल सहायता हेतु है — जीवन के खतरे में 112 डायल करें।'
      : 'AI guidance is unverified — call 112 in life-threatening emergencies.';
  String get chatEmptyHint => isHindi
      ? 'अपनी स्थिति के अनुसार चरण-दर-चरण सहायता के लिए नीचे पूछें या त्वरित प्रश्न चुनें।'
      : 'Ask a follow-up question below or tap a quick prompt for step-by-step help grounded in this incident.';
  String get chatInputHint => isHindi
      ? 'अगला कदम या स्पष्टीकरण पूछें...'
      : 'Ask for next steps or clarification...';
  String get chatSendLabel =>
      isHindi ? 'AI को संदेश भेजें' : 'Send follow-up question to AI';
  String get chatThinking => isHindi
      ? 'चरण-दर-चरण उत्तर तैयार हो रहा है...'
      : 'Preparing step-by-step guidance...';
  String get chatErrorFallback => isHindi
      ? 'अभी AI उत्तर नहीं मिल सका। कृपया ऊपर दी गई सत्यापित हेल्पलाइन (112 / 108) देखें या पुनः प्रयास करें।'
      : 'Could not reach AI right now. Refer to the verified helplines (112 / 108) or try sending again.';
  List<String> get chatQuickPrompts => isHindi
      ? const <String>[
          'पहले कदम को विस्तार से चरण-दर-चरण समझाएं।',
          'मदद आने तक क्या सावधानियां बरतें?',
          'आपातकालीन कॉल पर संक्षेप में क्या बताएं?',
        ]
      : const <String>[
          'Walk me through Step 1 step-by-step.',
          'What should we do while waiting for help?',
          'What key facts should I tell the 112 dispatcher?',
        ];

  String urgencyLabel(String key) {
    switch (key.toUpperCase()) {
      case 'CRITICAL':
        return isHindi ? 'अति गंभीर (CRITICAL)' : 'CRITICAL';
      case 'HIGH':
        return isHindi ? 'उच्च (HIGH)' : 'HIGH';
      case 'MODERATE':
        return isHindi ? 'मध्यम (MODERATE)' : 'MODERATE';
      default:
        return isHindi ? 'सामान्य (LOW)' : 'LOW';
    }
  }

  String categoryLabel(String key) {
    switch (key.toUpperCase()) {
      case 'FLOOD':
        return isHindi ? 'बाढ़ आपातकाल' : 'Flood Emergency';
      case 'MEDICAL':
        return isHindi ? 'चिकित्सा आपातकाल' : 'Medical Emergency';
      case 'ROAD_ACCIDENT':
        return isHindi ? 'सड़क दुर्घटना' : 'Road Accident';
      case 'MISSING_PERSON':
        return isHindi ? 'लापता व्यक्ति' : 'Missing Person';
      case 'FOOD_SHORTAGE':
        return isHindi ? 'खाद्य / आपूर्ति संकट' : 'Food & Aid';
      case 'FIRE':
        return isHindi ? 'आग / बचाव' : 'Fire Emergency';
      case 'PUBLIC_SAFETY':
        return isHindi ? 'जन सुरक्षा' : 'Public Safety';
      default:
        return isHindi ? 'आपातकाल' : 'Emergency';
    }
  }
}
