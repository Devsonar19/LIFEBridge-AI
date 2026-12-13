/// Bilingual (English / Hindi) UI string catalog for LIFEBridge AI.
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
      ? 'त्वरित आपातकालीन ट्राइएज और सहायता'
      : 'Instant Multimodal Crisis Triage';
  String get heroSubtitle => isHindi
      ? 'अंग्रेज़ी, हिंदी या हिंग्लिश में स्थिति लिखें, फ़ोटो जोड़ें या वॉइस नोट रिकॉर्ड करें।'
      : 'Describe what is happening in English, Hindi, or Hinglish—attach a photo, voice note, or GPS.';

  String get inputHint => isHindi
      ? 'आपातकाल का विवरण लिखें (जैसे: स्कूल के बाहर घुटनों तक पानी, बिजली का खंभा झुका है)...'
      : 'Describe the emergency in English, Hindi, or Hinglish...';

  String get addPhoto => isHindi ? 'फ़ोटो जोड़ें' : 'Photo';
  String get recordVoice => isHindi ? 'वॉइस नोट' : 'Voice';
  String get stopVoice => isHindi ? 'रिकॉर्डिंग रोकें' : 'Stop';
  String get uploadAudio => isHindi ? 'ऑडियो अपलोड' : 'Audio File';
  String get attachGps => isHindi ? 'जीपीएस' : 'GPS';
  String get analyzeCrisis => isHindi ? 'संकट का विश्लेषण करें' : 'Analyze Crisis';

  String get demoStripTitle =>
      isHindi ? 'लाइव डेमो परिदृश्य आज़माएं' : 'Try a Live Scenario';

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
  String get callNow => isHindi ? 'कॉल करें' : 'Call';
  String get copyNumber => isHindi ? 'कॉपी करें' : 'Copy';
  String get copiedToast => isHindi ? 'क्लिपबोर्ड पर कॉपी किया गया' : 'Copied to clipboard';

  String get aiDisclaimerPill => isHindi
      ? 'AI-सहायता प्राप्त ट्राइएज — अधिकारियों से पुष्टि करें'
      : 'AI-Assisted Triage — Verify with Authorities';
  String get userReportedHeader =>
      isHindi ? 'उपयोगकर्ता द्वारा दी गई जानकारी' : 'User-Reported Details';
  String get visualFindingsHeader => isHindi
      ? 'AI दृश्य अवलोकन (असत्यापित)'
      : 'AI Visual Observations (Unverified)';
  String get visualFindingsCaption => isHindi
      ? 'अपलोड की गई छवि से पहचाना गया — मौके पर पुष्टि आवश्यक'
      : 'Detected from uploaded image — verify on site';

  String get actionPlanTitle =>
      isHindi ? 'तत्काल सुरक्षा कार्य योजना' : 'Immediate Safety Action Plan';
  String get doImmediately =>
      isHindi ? 'तुरंत करें (Do Immediately)' : 'Do Immediately';
  String get avoidSteps => isHindi ? 'इनसे बचें (Avoid)' : 'Avoid';

  String get missingInfoTitle =>
      isHindi ? 'क्या जानकारी अधूरी है? संदर्भ जोड़ें:' : "What's Missing? Add quick context:";
  String get clarificationHint =>
      isHindi ? 'अतिरिक्त विवरण लिखें...' : 'Add clarifying detail...';
  String get updateAnalysis =>
      isHindi ? 'विश्लेषण अपडेट करें' : 'Update Analysis';

  String get verifiedResourcesTitle => isHindi
      ? 'सत्यापित आपातकालीन सहायता'
      : 'Verified Emergency Resources';
  String get verifiedBadge => isHindi ? 'सत्यापित' : 'Verified';
  String get nearbyMapsTitle =>
      isHindi ? 'Google Maps पर नज़दीकी सहायता खोजें' : 'Find Nearby on Google Maps';

  String get generateSitRep =>
      isHindi ? 'शेयर करने योग्य SitRep बनाएं' : 'Generate Shareable SitRep';
  String get newReport => isHindi ? 'नई रिपोर्ट' : 'New Report';

  String get sitRepTitle =>
      isHindi ? 'स्थिति रिपोर्ट (SitRep)' : 'Situation Report (SitRep)';
  String get copyWhatsApp =>
      isHindi ? 'WhatsApp / SMS के लिए कॉपी करें' : 'Copy for WhatsApp / SMS';
  String get exportPdf => isHindi ? 'PDF डाउनलोड / प्रिंट' : 'Export PDF';

  String get historyTitle => isHindi ? 'हाल की घटनाएं' : 'Incident History';
  String get historyEmpty => isHindi
      ? 'अभी कोई सहेजी गई घटना नहीं है।'
      : 'No saved incidents yet.';
  String get clearHistory => isHindi ? 'इतिहास साफ़ करें' : 'Clear All';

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

  String get audioRecorded => isHindi ? 'वॉइस नोट संलग्न' : 'Voice Note Attached';
  String get gpsAttached => isHindi ? 'GPS संलग्न' : 'GPS Attached';
  String get gpsFetching => isHindi ? 'लोकेशन प्राप्त हो रही है...' : 'Locating...';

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
        return isHindi ? 'बाढ़ / जलभराव' : 'Flood';
      case 'MEDICAL':
        return isHindi ? 'चिकित्सा आपातकाल' : 'Medical';
      case 'ROAD_ACCIDENT':
        return isHindi ? 'सड़क दुर्घटना' : 'Road Accident';
      case 'MISSING_PERSON':
        return isHindi ? 'लापता व्यक्ति' : 'Missing Person';
      case 'FOOD_SHORTAGE':
        return isHindi ? 'खाद्य / आपूर्ति संकट' : 'Food & Aid';
      case 'FIRE':
        return isHindi ? 'आग / बचाव' : 'Fire';
      case 'PUBLIC_SAFETY':
        return isHindi ? 'जन सुरक्षा' : 'Public Safety';
      default:
        return isHindi ? 'आपातकाल' : 'Emergency';
    }
  }
}
