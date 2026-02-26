import 'package:vivahbandhan/core/enums/religion_enum.dart';

/// Central constants used throughout the VivahBandhan application.
class AppConstants {
  AppConstants._();

  // ──────────────────────────────────────────────────────────────────────────
  // App Identity
  // ──────────────────────────────────────────────────────────────────────────

  static const String appName = 'VivahBandhan';
  static const String appTagline = 'Where Hearts Meet Traditions';
  static const String profileIdPrefix = 'VB';
  static const String appSupportEmail = 'support@vivahbandhan.com';
  static const String appWebsite = 'https://www.vivahbandhan.com';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.vivahbandhan.app';
  static const String appStoreUrl =
      'https://apps.apple.com/app/vivahbandhan/id0000000000';
  static const String privacyPolicyUrl =
      'https://www.vivahbandhan.com/privacy-policy';
  static const String termsOfServiceUrl =
      'https://www.vivahbandhan.com/terms-of-service';

  // ──────────────────────────────────────────────────────────────────────────
  // Numeric Limits
  // ──────────────────────────────────────────────────────────────────────────

  static const int maxProfilePhotos = 8;
  static const int minAge = 18;
  static const int maxAge = 70;
  static const int maxBioLength = 500;
  static const int otpLength = 6;
  static const int otpExpirySeconds = 120;
  static const int maxFreeInterestsPerDay = 10;
  static const int maxFreeProfileViewsPerDay = 20;
  static const int profilePhotoMaxSizeBytes = 5 * 1024 * 1024; // 5 MB

  // ──────────────────────────────────────────────────────────────────────────
  // Firebase Collection Names
  // ──────────────────────────────────────────────────────────────────────────

  static const String usersCollection = 'users';
  static const String profilesCollection = 'profiles';
  static const String matchesCollection = 'matches';
  static const String interestsCollection = 'interests';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String reportsCollection = 'reports';
  static const String subscriptionsCollection = 'subscriptions';
  static const String notificationsCollection = 'notifications';

  // ──────────────────────────────────────────────────────────────────────────
  // Storage Paths
  // ──────────────────────────────────────────────────────────────────────────

  static const String profilePhotosPath = 'profile_photos';
  static const String verificationDocsPath = 'verification_docs';

  // ──────────────────────────────────────────────────────────────────────────
  // Hive Box Names
  // ──────────────────────────────────────────────────────────────────────────

  static const String userBox = 'user_box';
  static const String settingsBox = 'settings_box';
  static const String cacheBox = 'cache_box';
  static const String recentSearchesBox = 'recent_searches_box';

  // ──────────────────────────────────────────────────────────────────────────
  // Height Range (in cm)
  // ──────────────────────────────────────────────────────────────────────────

  static const int minHeightCm = 120;
  static const int maxHeightCm = 220;

  // ──────────────────────────────────────────────────────────────────────────
  // Castes by Religion
  // ──────────────────────────────────────────────────────────────────────────

  static const Map<Religion, List<String>> castesByReligion = {
    Religion.hindu: [
      'Agarwal',
      'Ahir / Yadav',
      'Arora',
      'Bania',
      'Brahmin - Gaur',
      'Brahmin - Iyer',
      'Brahmin - Iyengar',
      'Brahmin - Kanyakubja',
      'Brahmin - Kulin',
      'Brahmin - Maithil',
      'Brahmin - Namboodiri',
      'Brahmin - Saraswat',
      'Brahmin - Saryuparin',
      'Brahmin - Tyagi',
      'Brahmin - Other',
      'Chambhar',
      'Chandravanshi Kahar',
      'Chettiar',
      'Devanga',
      'Dhobi',
      'Ezhava / Thiyya',
      'Garhwali',
      'Gounder',
      'Gowda',
      'Gujar',
      'Gujjar',
      'Gupta',
      'Jaiswal',
      'Jat',
      'Julaha',
      'Kalar',
      'Kalita',
      'Kamboj',
      'Kamma',
      'Kapu',
      'Kayastha',
      'Khandayat',
      'Khatik',
      'Khatri',
      'Koiri',
      'Koli',
      'Kshatriya',
      'Kumhar / Prajapati',
      'Kunbi',
      'Kurmi',
      'Kushwaha',
      'Lingayat',
      'Lodhi Rajput',
      'Mahar',
      'Maheshwari',
      'Mala',
      'Mali',
      'Maratha',
      'Marwari',
      'Maurya',
      'Meena',
      'Mudaliar',
      'Nagar',
      'Naicker',
      'Naidu',
      'Nair',
      'Namasudra',
      'Oswal',
      'Padmashali',
      'Pal',
      'Patel / Patidar',
      'Patil',
      'Pillai',
      'Rajbhar',
      'Rajput',
      'Reddy',
      'Relli',
      'Saini',
      'Saurashtra',
      'Scheduled Caste (SC)',
      'Scheduled Tribe (ST)',
      'Sethi',
      'Shimpi',
      'Sonar / Sunar',
      'Teli',
      'Thevar / Mukkulathor',
      'Vaish',
      'Vaishnav',
      'Vaishya',
      'Vanniyar',
      'Velama',
      'Vishwakarma',
      'Vokkaliga',
      'Yadav',
      'Other',
    ],
    Religion.muslim: [
      'Ansari',
      'Arain',
      'Awan',
      'Bohra',
      'Deobandi',
      'Hanafi',
      'Jat',
      'Khoja',
      'Lebbai',
      'Malik',
      'Mapila',
      'Memon',
      'Mughal',
      'Pathan',
      'Qureshi',
      'Rajput',
      'Rowther',
      'Sayyad',
      'Shaikh',
      'Shia',
      'Shia - Bohra',
      'Shia - Imami Ismaili',
      'Shia - Ithna Ashari',
      'Shia - Zaidi',
      'Siddiqui',
      'Sunni',
      'Sunni - Barelvi',
      'Sunni - Deobandi',
      'Sunni - Ehle Hadees',
      'Sunni - Hanafi',
      'Sunni - Shafi',
      'Syed',
      'Unspecified Muslim',
      'Other',
    ],
    Religion.christian: [
      'Anglo Indian',
      'Born Again',
      'Catholic - Latin',
      'Catholic - Syro Malabar',
      'Catholic - Syro Malankara',
      'Catholic - Roman',
      'Catholic - Knanaya',
      'Church of North India (CNI)',
      'Church of South India (CSI)',
      'Evangelist',
      'Jacobite',
      'Knanaya',
      'Latter Day Saints',
      'Marthomite',
      'Methodist',
      'Orthodox',
      'Pentecost',
      'Presbyterian',
      'Protestant',
      'Seventh-day Adventist',
      'Syrian Catholic',
      'Syrian Orthodox',
      'Unspecified Christian',
      'Other',
    ],
    Religion.sikh: [
      'Arora',
      'Bhatia',
      'Ghumar',
      'Jat',
      'Kamboj',
      'Khatri',
      'Labana',
      'Majhabi',
      'Nai',
      'Rajput',
      'Ramgharia',
      'Ravidasia',
      'Saini',
      'Tonk Kshatriya',
      'Unspecified Sikh',
      'Other',
    ],
    Religion.jain: [
      'Agarwal',
      'Digambar',
      'Jaiswal',
      'Khandelwal',
      'Oswal',
      'Porwal',
      'Shwetambar',
      'Terapanthi',
      'Unspecified Jain',
      'Other',
    ],
    Religion.buddhist: [
      'Mahar',
      'Newar',
      'Theravada',
      'Mahayana',
      'Vajrayana',
      'Zen',
      'Vipassana',
      'Ambedkarite',
      'Unspecified Buddhist',
      'Other',
    ],
    Religion.parsi: [
      'Irani',
      'Parsi',
      'Other',
    ],
    Religion.jewish: [
      'Bene Israel',
      'Cochin Jews',
      'Baghdadi Jews',
      'Other',
    ],
    Religion.bahai: [
      'Unspecified',
      'Other',
    ],
    Religion.spiritual: [
      'Unspecified',
      'Other',
    ],
    Religion.interfaith: [
      'Unspecified',
      'Other',
    ],
    Religion.noReligion: [
      'Unspecified',
      'Other',
    ],
    Religion.other: [
      'Unspecified',
      'Other',
    ],
  };

  // ──────────────────────────────────────────────────────────────────────────
  // Mother Tongues
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> motherTongues = [
    'Assamese',
    'Bengali',
    'Bhojpuri',
    'Bodo',
    'Chhattisgarhi',
    'Dogri',
    'English',
    'Garhwali',
    'Gujarati',
    'Haryanvi',
    'Hindi',
    'Kannada',
    'Kashmiri',
    'Khasi',
    'Kokborok',
    'Konkani',
    'Kumaoni',
    'Maithili',
    'Malayalam',
    'Manipuri / Meitei',
    'Marathi',
    'Marwari',
    'Mizo',
    'Nagamese',
    'Nepali',
    'Odia',
    'Punjabi',
    'Rajasthani',
    'Sanskrit',
    'Santali',
    'Sindhi',
    'Tamil',
    'Telugu',
    'Tulu',
    'Urdu',
    'Other',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Rashis (Zodiac Signs)
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> rashis = [
    'Mesh (Aries)',
    'Vrishabh (Taurus)',
    'Mithun (Gemini)',
    'Kark (Cancer)',
    'Simha (Leo)',
    'Kanya (Virgo)',
    'Tula (Libra)',
    'Vrishchik (Scorpio)',
    'Dhanu (Sagittarius)',
    'Makar (Capricorn)',
    'Kumbh (Aquarius)',
    'Meen (Pisces)',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Nakshatras
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> nakshatras = [
    'Ashwini',
    'Bharani',
    'Krittika',
    'Rohini',
    'Mrigashira',
    'Ardra',
    'Punarvasu',
    'Pushya',
    'Ashlesha',
    'Magha',
    'Purva Phalguni',
    'Uttara Phalguni',
    'Hasta',
    'Chitra',
    'Swati',
    'Vishakha',
    'Anuradha',
    'Jyeshtha',
    'Mula',
    'Purva Ashadha',
    'Uttara Ashadha',
    'Shravana',
    'Dhanishta',
    'Shatabhisha',
    'Purva Bhadrapada',
    'Uttara Bhadrapada',
    'Revati',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Gotras
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> gotras = [
    'Agastya',
    'Angirasa',
    'Atri',
    'Bharadwaj',
    'Bhrigu',
    'Dhananjaya',
    'Garg',
    'Gautam',
    'Harita',
    'Jamadagni',
    'Kanva',
    'Kashyap',
    'Katyayan',
    'Kaundinya',
    'Kutsa',
    'Mandavya',
    'Maudgalya',
    'Naidhruva',
    'Parashara',
    'Sandilya',
    'Shandilya',
    'Shatamarshana',
    'Shringi',
    'Upamanyu',
    'Vashishtha',
    'Vatsa',
    'Vishvamitra',
    'Other',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Manglik Status
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> manglikOptions = [
    'Yes',
    'No',
    'Anshik (Partial)',
    "Don't Know",
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Occupations
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> occupations = [
    'Accountant',
    'Actor / Model',
    'Administrative Professional',
    'Advertising Professional',
    'Advocate / Lawyer',
    'Agriculture Professional',
    'Air Hostess / Flight Steward',
    'Architect',
    'Armed Forces',
    'Artist / Designer',
    'Auditor',
    'Banking Professional',
    'Beautician',
    'Broker / Agent',
    'Business Owner / Entrepreneur',
    'CA / CPA',
    'Chef / Cook',
    'Civil Engineer',
    'Civil Servant / Government Employee',
    'Company Secretary',
    'Consultant',
    'Content Writer / Journalist',
    'Contractor',
    'Corporate Professional',
    'Customer Support',
    'Data Analyst',
    'Data Scientist',
    'Dentist',
    'Doctor',
    'Driver',
    'Economist',
    'Education Professional / Teacher',
    'Electrical Engineer',
    'Event Manager',
    'Fashion Designer',
    'Film / Entertainment Professional',
    'Finance Professional',
    'Fitness Trainer',
    'Freelancer',
    'Hardware Professional',
    'Health Care Professional',
    'Hotel / Hospitality Professional',
    'HR Professional',
    'Import / Export Professional',
    'Insurance Professional',
    'Interior Designer',
    'IT / Software Professional',
    'Journalist',
    'Judge',
    'Lab Technician',
    'Lecturer / Professor',
    'Legal Professional',
    'Librarian',
    'Management Professional',
    'Marine Professional',
    'Marketing Professional',
    'Mechanical Engineer',
    'Media Professional',
    'Medical Researcher',
    'Merchant Navy',
    'Nurse',
    'Nutritionist / Dietitian',
    'Pharmacist',
    'Photographer',
    'Physiotherapist',
    'Pilot',
    'Police / Law Enforcement',
    'Politician',
    'Private Service',
    'Product Manager',
    'Professor',
    'Project Manager',
    'Psychologist',
    'Public Relations Professional',
    'Railway Employee',
    'Real Estate Professional',
    'Research Scholar',
    'Retired',
    'Sales Professional',
    'Scientist',
    'Self Employed',
    'Shipping Professional',
    'Social Worker',
    'Software Developer',
    'Sports Professional',
    'Stockbroker',
    'Student',
    'Surgeon',
    'Textile Professional',
    'Travel Professional',
    'UI/UX Designer',
    'Veterinary Doctor',
    'Yoga Trainer',
    'Not Working',
    'Other',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Family Type
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> familyTypes = [
    'Joint Family',
    'Nuclear Family',
    'Other',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Family Values
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> familyValues = [
    'Traditional',
    'Moderate',
    'Liberal',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Family Affluence
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> familyAffluence = [
    'Affluent',
    'Upper Middle Class',
    'Middle Class',
    'Lower Middle Class',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Diet Preferences
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> dietPreferences = [
    'Vegetarian',
    'Non-Vegetarian',
    'Eggetarian',
    'Vegan',
    'Jain',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Drinking / Smoking Habits
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> drinkingHabits = [
    'Non-Drinker',
    'Social Drinker',
    'Regular Drinker',
  ];

  static const List<String> smokingHabits = [
    'Non-Smoker',
    'Occasional Smoker',
    'Regular Smoker',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Annual Income Ranges
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> annualIncomeRanges = [
    'Below 2 Lakh',
    '2-4 Lakh',
    '4-6 Lakh',
    '6-8 Lakh',
    '8-10 Lakh',
    '10-15 Lakh',
    '15-20 Lakh',
    '20-30 Lakh',
    '30-50 Lakh',
    '50-75 Lakh',
    '75 Lakh - 1 Crore',
    '1 Crore+',
    'Not Disclosed',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Body Type
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> bodyTypes = [
    'Slim',
    'Average',
    'Athletic',
    'Heavy',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Complexion
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> complexions = [
    'Very Fair',
    'Fair',
    'Wheatish',
    'Wheatish Brown',
    'Dark',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Disability Options
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> disabilityOptions = [
    'None',
    'Physically Challenged',
    'Visually Impaired',
    'Hearing Impaired',
    'Speech Impaired',
    'Other',
  ];

  // ──────────────────────────────────────────────────────────────────────────
  // Blood Groups
  // ──────────────────────────────────────────────────────────────────────────

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
}
