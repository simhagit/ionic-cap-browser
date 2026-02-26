import 'package:equatable/equatable.dart';

/// Vedic horoscope (Kundali) matching utilities for VivahBandhan.
///
/// Implements the traditional **Ashtakoot Milan** (8-fold compatibility)
/// scoring system used across North India, also known as *Gun Milan*.
/// The maximum score is **36 points** spread across 8 categories (Koots).
///
/// Each person's Nakshatra (birth star) determines their attributes for
/// matching. The 27 Nakshatras are indexed 0-26 in the order:
///   Ashwini, Bharani, Krittika, Rohini, Mrigashira, Ardra, Punarvasu,
///   Pushya, Ashlesha, Magha, Purva Phalguni, Uttara Phalguni, Hasta,
///   Chitra, Swati, Vishakha, Anuradha, Jyeshtha, Mula, Purva Ashadha,
///   Uttara Ashadha, Shravana, Dhanishtha, Shatabhisha, Purva Bhadrapada,
///   Uttara Bhadrapada, Revati.
class KundaliUtils {
  KundaliUtils._();

  // ===========================================================================
  // Nakshatra names (0-indexed)
  // ===========================================================================

  static const List<String> nakshatraNames = [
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
    'Dhanishtha',
    'Shatabhisha',
    'Purva Bhadrapada',
    'Uttara Bhadrapada',
    'Revati',
  ];

  // ===========================================================================
  // Rashi (Moon sign) names
  // ===========================================================================

  static const List<String> rashiNames = [
    'Mesha',      // Aries
    'Vrishabha',  // Taurus
    'Mithuna',    // Gemini
    'Karka',      // Cancer
    'Simha',      // Leo
    'Kanya',      // Virgo
    'Tula',       // Libra
    'Vrishchika', // Scorpio
    'Dhanu',      // Sagittarius
    'Makara',     // Capricorn
    'Kumbha',     // Aquarius
    'Meena',      // Pisces
  ];

  // ===========================================================================
  // Nakshatra -> Rashi mapping
  // ===========================================================================

  /// Maps each Nakshatra index (0-26) to its Rashi index (0-11).
  ///
  /// Each Rashi spans 2.25 Nakshatras. The standard mapping is:
  ///   Mesha: Ashwini, Bharani, Krittika (1/4)
  ///   Vrishabha: Krittika (3/4), Rohini, Mrigashira (1/2)
  ///   ... and so on.
  ///
  /// For simplicity in Gun Milan, the primary Rashi assignment per Nakshatra:
  static const List<int> _nakshatraToRashi = [
    0, 0, 1, 1, 1, 2, 2, 3, 3, // Ashwini(0)->Mesha ... Ashlesha(8)->Karka
    4, 4, 5, 5, 5, 6, 6, 7, 7, // Magha(9)->Simha ... Jyeshtha(17)->Vrishchika
    8, 8, 9, 9, 9, 10, 10, 11, 11, // Mula(18)->Dhanu ... Revati(26)->Meena
  ];

  /// Returns the Rashi index (0-11) for a given Nakshatra index (0-26).
  static int getRashi(int nakshatraIndex) {
    assert(nakshatraIndex >= 0 && nakshatraIndex < 27);
    return _nakshatraToRashi[nakshatraIndex];
  }

  // ===========================================================================
  // Rashi -> Rashi Lord (planet) mapping
  // ===========================================================================

  /// Planet indices: 0=Sun, 1=Moon, 2=Mars, 3=Mercury, 4=Jupiter,
  /// 5=Venus, 6=Saturn, 7=Rahu, 8=Ketu
  ///
  /// Rashi lords: Mesha->Mars, Vrishabha->Venus, Mithuna->Mercury,
  /// Karka->Moon, Simha->Sun, Kanya->Mercury, Tula->Venus,
  /// Vrishchika->Mars, Dhanu->Jupiter, Makara->Saturn,
  /// Kumbha->Saturn, Meena->Jupiter
  static const List<int> _rashiLord = [
    2, 5, 3, 1, 0, 3, 5, 2, 4, 6, 6, 4,
  ];

  static int getRashiLord(int rashiIndex) {
    assert(rashiIndex >= 0 && rashiIndex < 12);
    return _rashiLord[rashiIndex];
  }

  static const List<String> planetNames = [
    'Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu',
  ];

  // ===========================================================================
  // 1. VARNA KOOT (1 point) - Spiritual compatibility / ego level
  // ===========================================================================

  /// Varna (spiritual caste) assigned to each Nakshatra.
  /// 0=Brahmin, 1=Kshatriya, 2=Vaishya, 3=Shudra
  static const List<int> _nakshatraVarna = [
    1, 3, 2, 3, 2, 0, 0, 1, 3, // Ashwini..Ashlesha
    1, 0, 1, 2, 2, 0, 0, 3, 1, // Magha..Jyeshtha
    0, 1, 3, 2, 2, 3, 0, 1, 3, // Mula..Revati
  ];

  /// Calculates the Varna Koot score (0 or 1).
  ///
  /// The groom's Varna should be equal to or higher than the bride's.
  /// Brahmin(0) > Kshatriya(1) > Vaishya(2) > Shudra(3).
  static double calculateVarna(int groomNakshatra, int brideNakshatra) {
    final groomVarna = _nakshatraVarna[groomNakshatra];
    final brideVarna = _nakshatraVarna[brideNakshatra];

    // Groom's varna index <= bride's varna index means groom is equal or higher.
    if (groomVarna <= brideVarna) return 1;
    return 0;
  }

  // ===========================================================================
  // 2. VASHYA KOOT (2 points) - Dominance / mutual attraction
  // ===========================================================================

  /// Vashya category for each Rashi.
  /// 0=Manav(Human), 1=Vanchar(Wild), 2=Chatushpad(Quadruped),
  /// 3=Jalchar(Aquatic), 4=Keeta(Insect)
  static const List<int> _rashiVashya = [
    2, 2, 0, 3, 1, 0, 0, 4, 0, 2, 0, 3,
  ];

  /// Vashya compatibility matrix [groomVashya][brideVashya] -> score.
  /// Rows and columns: 0=Manav, 1=Vanchar, 2=Chatushpad, 3=Jalchar, 4=Keeta
  static const List<List<double>> _vashyaMatrix = [
    // Manav  Vanchar Chatush Jalchar Keeta
    [2, 1, 1, 0.5, 0],   // Manav
    [0.5, 2, 1, 0, 1],   // Vanchar
    [0.5, 0, 2, 1, 0],   // Chatushpad
    [1, 0.5, 0.5, 2, 0], // Jalchar
    [0, 0.5, 0, 0.5, 2], // Keeta
  ];

  /// Calculates the Vashya Koot score (0, 0.5, 1, or 2).
  static double calculateVashya(int groomNakshatra, int brideNakshatra) {
    final groomRashi = getRashi(groomNakshatra);
    final brideRashi = getRashi(brideNakshatra);
    final groomVashya = _rashiVashya[groomRashi];
    final brideVashya = _rashiVashya[brideRashi];

    return _vashyaMatrix[groomVashya][brideVashya];
  }

  // ===========================================================================
  // 3. TARA KOOT (3 points) - Birth star compatibility / destiny
  // ===========================================================================

  /// Calculates the Tara Koot score (0 or 3).
  ///
  /// The Tara is computed as `(brideNakshatra - groomNakshatra) % 9`
  /// (and vice-versa). Certain remainders are auspicious.
  static double calculateTara(int groomNakshatra, int brideNakshatra) {
    // Count from groom's Nakshatra to bride's
    final taraGroom = ((brideNakshatra - groomNakshatra) % 27 + 27) % 27;
    final taraBride = ((groomNakshatra - brideNakshatra) % 27 + 27) % 27;

    final remainderGroom = (taraGroom % 9) + 1; // 1-based remainder
    final remainderBride = (taraBride % 9) + 1;

    // Auspicious Taras: 1 (Janma), 2 (Sampat), 4 (Kshema), 6 (Sadhana), 8 (Mitra), 9 (Ati-Mitra)
    // Inauspicious: 3 (Vipat), 5 (Pratyari), 7 (Vadha)
    const auspicious = {1, 2, 4, 6, 8, 9};

    final groomOk = auspicious.contains(remainderGroom);
    final brideOk = auspicious.contains(remainderBride);

    if (groomOk && brideOk) return 3;
    if (groomOk || brideOk) return 1.5;
    return 0;
  }

  // ===========================================================================
  // 4. YONI KOOT (4 points) - Physical / sexual compatibility
  // ===========================================================================

  /// Yoni (animal symbol) for each Nakshatra.
  /// 0=Horse, 1=Elephant, 2=Sheep, 3=Serpent, 4=Dog, 5=Cat,
  /// 6=Rat, 7=Cow, 8=Buffalo, 9=Tiger, 10=Hare, 11=Monkey,
  /// 12=Mongoose, 13=Lion
  static const List<int> _nakshatraYoni = [
    0, 1, 2, 3, 3, 4, 5, 2, 5, // Ashwini..Ashlesha
    6, 6, 7, 8, 9, 8, 9, 10, 10, // Magha..Jyeshtha
    4, 11, 12, 11, 13, 0, 13, 7, 1, // Mula..Revati
  ];

  /// Yoni compatibility matrix (14x14). Scores: 4=Same, 3=Friendly,
  /// 2=Neutral, 1=Enemy, 0=Sworn Enemy.
  ///
  /// Row/Column order: Horse(0), Elephant(1), Sheep(2), Serpent(3),
  /// Dog(4), Cat(5), Rat(6), Cow(7), Buffalo(8), Tiger(9), Hare(10),
  /// Monkey(11), Mongoose(12), Lion(13).
  static const List<List<int>> _yoniMatrix = [
    //  Hors Elep Shee Serp Dog  Cat  Rat  Cow  Buff Tige Hare Monk Mong Lion
    [4, 2, 2, 3, 2, 2, 2, 1, 1, 1, 2, 3, 2, 1], // Horse
    [2, 4, 3, 3, 2, 2, 2, 2, 3, 1, 2, 3, 2, 0], // Elephant
    [2, 3, 4, 2, 1, 2, 1, 3, 3, 1, 2, 2, 2, 1], // Sheep
    [3, 3, 2, 4, 2, 1, 1, 1, 1, 2, 2, 2, 0, 2], // Serpent
    [2, 2, 1, 2, 4, 1, 1, 2, 2, 1, 1, 2, 2, 1], // Dog
    [2, 2, 2, 1, 1, 4, 0, 2, 2, 1, 2, 3, 2, 1], // Cat
    [2, 2, 1, 1, 1, 0, 4, 2, 2, 1, 2, 2, 1, 2], // Rat
    [1, 2, 3, 1, 2, 2, 2, 4, 3, 1, 2, 2, 2, 0], // Cow
    [1, 3, 3, 1, 2, 2, 2, 3, 4, 2, 2, 2, 1, 1], // Buffalo
    [1, 1, 1, 2, 1, 1, 1, 1, 2, 4, 1, 1, 2, 1], // Tiger
    [2, 2, 2, 2, 1, 2, 2, 2, 2, 1, 4, 2, 2, 0], // Hare
    [3, 3, 2, 2, 2, 3, 2, 2, 2, 1, 2, 4, 3, 2], // Monkey
    [2, 2, 2, 0, 2, 2, 1, 2, 1, 2, 2, 3, 4, 2], // Mongoose
    [1, 0, 1, 2, 1, 1, 2, 0, 1, 1, 0, 2, 2, 4], // Lion
  ];

  /// Calculates the Yoni Koot score (0, 1, 2, 3, or 4).
  static double calculateYoni(int groomNakshatra, int brideNakshatra) {
    final groomYoni = _nakshatraYoni[groomNakshatra];
    final brideYoni = _nakshatraYoni[brideNakshatra];

    return _yoniMatrix[groomYoni][brideYoni].toDouble();
  }

  // ===========================================================================
  // 5. GRAHA MAITRI KOOT (5 points) - Mental compatibility / friendship
  // ===========================================================================

  /// Planetary friendship matrix.
  /// Indices: 0=Sun, 1=Moon, 2=Mars, 3=Mercury, 4=Jupiter, 5=Venus, 6=Saturn
  ///
  /// Values: 5=Best Friends(same), 4=Friends, 3=Neutral-Friend,
  ///         2=Neutral-Enemy, 1=Enemies, 0=Bitter Enemies
  ///
  /// Note: Rahu and Ketu are not used as Rashi lords, so the matrix is 7x7.
  static const List<List<double>> _grahaMaitriMatrix = [
    // Sun   Moon  Mars  Merc  Jup   Ven   Sat
    [5, 5, 5, 0, 5, 0, 0],   // Sun
    [5, 5, 3, 0.5, 5, 3, 0.5], // Moon
    [5, 5, 5, 0.5, 5, 3, 0.5], // Mars
    [5, 3, 0.5, 5, 3, 5, 5],   // Mercury
    [5, 5, 5, 3, 5, 0.5, 3],   // Jupiter
    [0, 3, 0.5, 5, 3, 5, 5],   // Venus
    [0, 0.5, 0.5, 5, 3, 5, 5], // Saturn
  ];

  /// Calculates the Graha Maitri Koot score (0 to 5).
  static double calculateGrahaMaitri(int groomNakshatra, int brideNakshatra) {
    final groomRashi = getRashi(groomNakshatra);
    final brideRashi = getRashi(brideNakshatra);
    final groomLord = getRashiLord(groomRashi);
    final brideLord = getRashiLord(brideRashi);

    // Rahu(7) and Ketu(8) don't appear as lords, but guard against it.
    if (groomLord > 6 || brideLord > 6) return 0;

    return _grahaMaitriMatrix[groomLord][brideLord];
  }

  // ===========================================================================
  // 6. GANA KOOT (6 points) - Temperament / nature compatibility
  // ===========================================================================

  /// Gana (temperament) for each Nakshatra.
  /// 0=Deva (divine), 1=Manushya (human), 2=Rakshasa (demon)
  static const List<int> _nakshatraGana = [
    0, 1, 2, 1, 0, 1, 0, 0, 2, // Ashwini..Ashlesha
    2, 1, 1, 0, 2, 0, 2, 0, 2, // Magha..Jyeshtha
    2, 1, 1, 0, 2, 2, 1, 1, 0, // Mula..Revati
  ];

  /// Gana compatibility matrix [groomGana][brideGana] -> score (0 or 6).
  static const List<List<double>> _ganaMatrix = [
    //  Deva  Manushya  Rakshasa
    [6, 6, 1],   // Deva
    [5, 6, 0],   // Manushya
    [1, 0, 6],   // Rakshasa
  ];

  /// Calculates the Gana Koot score (0, 1, 5, or 6).
  static double calculateGana(int groomNakshatra, int brideNakshatra) {
    final groomGana = _nakshatraGana[groomNakshatra];
    final brideGana = _nakshatraGana[brideNakshatra];

    return _ganaMatrix[groomGana][brideGana];
  }

  // ===========================================================================
  // 7. BHAKOOT KOOT (7 points) - Love & family compatibility
  // ===========================================================================

  /// Calculates the Bhakoot Koot score (0 or 7).
  ///
  /// Bhakoot is based on the relative position of the two Rashis.
  /// Inauspicious combinations (0 points):
  ///   - 2/12 (second and twelfth from each other)
  ///   - 5/9  (fifth and ninth)
  ///   - 6/8  (sixth and eighth)
  /// All other combinations score full 7 points.
  static double calculateBhakoot(int groomNakshatra, int brideNakshatra) {
    final groomRashi = getRashi(groomNakshatra);
    final brideRashi = getRashi(brideNakshatra);

    final diff = ((brideRashi - groomRashi) % 12 + 12) % 12;
    // diff is the bride's Rashi position counted from the groom's.

    // Inauspicious pairs (1-indexed from groom's Rashi):
    // 2/12 means diff == 1 or diff == 11
    // 5/9  means diff == 4 or diff == 8
    // 6/8  means diff == 5 or diff == 7
    const inauspicious = {1, 11, 4, 8, 5, 7};

    if (inauspicious.contains(diff)) return 0;
    return 7;
  }

  // ===========================================================================
  // 8. NADI KOOT (8 points) - Health & genetic compatibility
  // ===========================================================================

  /// Nadi type for each Nakshatra.
  /// 0=Aadi (Vata/Wind), 1=Madhya (Pitta/Bile), 2=Antya (Kapha/Phlegm)
  static const List<int> _nakshatraNadi = [
    0, 1, 2, 2, 1, 0, 0, 1, 2, // Ashwini..Ashlesha
    0, 1, 2, 2, 1, 0, 0, 1, 2, // Magha..Jyeshtha
    0, 1, 2, 2, 1, 0, 0, 1, 2, // Mula..Revati
  ];

  /// Calculates the Nadi Koot score (0 or 8).
  ///
  /// If both partners have the same Nadi, the score is 0 (Nadi Dosha).
  /// Different Nadis score full 8 points.
  static double calculateNadi(int groomNakshatra, int brideNakshatra) {
    final groomNadi = _nakshatraNadi[groomNakshatra];
    final brideNadi = _nakshatraNadi[brideNakshatra];

    if (groomNadi == brideNadi) return 0;
    return 8;
  }

  // ===========================================================================
  // Full Ashtakoot Milan calculation
  // ===========================================================================

  /// The maximum possible score in Ashtakoot Milan.
  static const double maxScore = 36.0;

  /// Performs the full Ashtakoot Milan (36-point matching).
  ///
  /// Both [groomNakshatra] and [brideNakshatra] should be 0-indexed
  /// Nakshatra values (0 = Ashwini, 26 = Revati).
  ///
  /// Returns a [KundaliMatchResult] with the individual and total scores.
  static KundaliMatchResult calculateAshtakootScore({
    required int groomNakshatra,
    required int brideNakshatra,
  }) {
    assert(groomNakshatra >= 0 && groomNakshatra < 27,
        'Groom Nakshatra must be 0-26, got $groomNakshatra');
    assert(brideNakshatra >= 0 && brideNakshatra < 27,
        'Bride Nakshatra must be 0-26, got $brideNakshatra');

    final varna = calculateVarna(groomNakshatra, brideNakshatra);
    final vashya = calculateVashya(groomNakshatra, brideNakshatra);
    final tara = calculateTara(groomNakshatra, brideNakshatra);
    final yoni = calculateYoni(groomNakshatra, brideNakshatra);
    final grahaMaitri = calculateGrahaMaitri(groomNakshatra, brideNakshatra);
    final gana = calculateGana(groomNakshatra, brideNakshatra);
    final bhakoot = calculateBhakoot(groomNakshatra, brideNakshatra);
    final nadi = calculateNadi(groomNakshatra, brideNakshatra);

    final totalScore =
        varna + vashya + tara + yoni + grahaMaitri + gana + bhakoot + nadi;

    return KundaliMatchResult(
      groomNakshatra: groomNakshatra,
      brideNakshatra: brideNakshatra,
      groomNakshatraName: nakshatraNames[groomNakshatra],
      brideNakshatraName: nakshatraNames[brideNakshatra],
      groomRashiName: rashiNames[getRashi(groomNakshatra)],
      brideRashiName: rashiNames[getRashi(brideNakshatra)],
      varnaScore: varna,
      vashyaScore: vashya,
      taraScore: tara,
      yoniScore: yoni,
      grahaMaitriScore: grahaMaitri,
      ganaScore: gana,
      bhakootScore: bhakoot,
      nadiScore: nadi,
      totalScore: totalScore,
    );
  }

  // ===========================================================================
  // Manglik (Mangal Dosha) compatibility
  // ===========================================================================

  /// Checks Manglik compatibility between two individuals.
  ///
  /// Mangal Dosha is traditionally considered problematic when only one
  /// partner is Manglik. If both are Manglik or neither is, it is
  /// considered compatible.
  ///
  /// Returns a [ManglikCompatibility] result.
  static ManglikCompatibility checkManglikCompatibility({
    required bool isGroomManglik,
    required bool isBrideManglik,
  }) {
    final isCompatible = isGroomManglik == isBrideManglik;

    String description;
    if (!isGroomManglik && !isBrideManglik) {
      description = 'Neither partner is Manglik. No Mangal Dosha concerns.';
    } else if (isGroomManglik && isBrideManglik) {
      description =
          'Both partners are Manglik. The Mangal Dosha is mutually cancelled.';
    } else if (isGroomManglik) {
      description =
          'Only the groom is Manglik. This may cause Mangal Dosha concerns. '
          'Consult an astrologer for remedies.';
    } else {
      description =
          'Only the bride is Manglik. This may cause Mangal Dosha concerns. '
          'Consult an astrologer for remedies.';
    }

    return ManglikCompatibility(
      isGroomManglik: isGroomManglik,
      isBrideManglik: isBrideManglik,
      isCompatible: isCompatible,
      description: description,
    );
  }

  // ===========================================================================
  // Interpretation helpers
  // ===========================================================================

  /// Returns a human-readable compatibility verdict based on the total score.
  static String getMatchVerdict(double totalScore) {
    if (totalScore >= 32) return 'Excellent Match';
    if (totalScore >= 25) return 'Very Good Match';
    if (totalScore >= 18) return 'Good Match (Recommended)';
    if (totalScore >= 14) return 'Average Match (Acceptable with remedies)';
    return 'Below Average (Not Recommended)';
  }

  /// Returns the Nadi name for a given Nakshatra.
  static String getNadiName(int nakshatraIndex) {
    const nadiNames = ['Aadi (Vata)', 'Madhya (Pitta)', 'Antya (Kapha)'];
    return nadiNames[_nakshatraNadi[nakshatraIndex]];
  }

  /// Returns the Gana name for a given Nakshatra.
  static String getGanaName(int nakshatraIndex) {
    const ganaNames = ['Deva (Divine)', 'Manushya (Human)', 'Rakshasa (Demon)'];
    return ganaNames[_nakshatraGana[nakshatraIndex]];
  }

  /// Returns the Yoni (animal) name for a given Nakshatra.
  static String getYoniName(int nakshatraIndex) {
    const yoniNames = [
      'Horse', 'Elephant', 'Sheep', 'Serpent', 'Dog', 'Cat', 'Rat',
      'Cow', 'Buffalo', 'Tiger', 'Hare', 'Monkey', 'Mongoose', 'Lion',
    ];
    return yoniNames[_nakshatraYoni[nakshatraIndex]];
  }

  /// Returns the Varna name for a given Nakshatra.
  static String getVarnaName(int nakshatraIndex) {
    const varnaNames = ['Brahmin', 'Kshatriya', 'Vaishya', 'Shudra'];
    return varnaNames[_nakshatraVarna[nakshatraIndex]];
  }
}

// =============================================================================
// Result classes
// =============================================================================

/// The complete result of an Ashtakoot Milan (8-fold) compatibility analysis.
class KundaliMatchResult extends Equatable {
  const KundaliMatchResult({
    required this.groomNakshatra,
    required this.brideNakshatra,
    required this.groomNakshatraName,
    required this.brideNakshatraName,
    required this.groomRashiName,
    required this.brideRashiName,
    required this.varnaScore,
    required this.vashyaScore,
    required this.taraScore,
    required this.yoniScore,
    required this.grahaMaitriScore,
    required this.ganaScore,
    required this.bhakootScore,
    required this.nadiScore,
    required this.totalScore,
  });

  /// Groom's Nakshatra index (0-26).
  final int groomNakshatra;

  /// Bride's Nakshatra index (0-26).
  final int brideNakshatra;

  /// Groom's Nakshatra display name.
  final String groomNakshatraName;

  /// Bride's Nakshatra display name.
  final String brideNakshatraName;

  /// Groom's Rashi (Moon sign) display name.
  final String groomRashiName;

  /// Bride's Rashi (Moon sign) display name.
  final String brideRashiName;

  /// Varna Koot score (max 1 point) - spiritual compatibility.
  final double varnaScore;

  /// Vashya Koot score (max 2 points) - dominance / mutual attraction.
  final double vashyaScore;

  /// Tara Koot score (max 3 points) - destiny / birth star compatibility.
  final double taraScore;

  /// Yoni Koot score (max 4 points) - physical / sexual compatibility.
  final double yoniScore;

  /// Graha Maitri Koot score (max 5 points) - mental / intellectual compatibility.
  final double grahaMaitriScore;

  /// Gana Koot score (max 6 points) - temperament / nature compatibility.
  final double ganaScore;

  /// Bhakoot Koot score (max 7 points) - love & family harmony.
  final double bhakootScore;

  /// Nadi Koot score (max 8 points) - health & genetic compatibility.
  final double nadiScore;

  /// Total Ashtakoot score (max 36 points).
  final double totalScore;

  /// The percentage score (0-100).
  double get percentage => (totalScore / KundaliUtils.maxScore) * 100;

  /// A human-readable verdict based on the total score.
  String get verdict => KundaliUtils.getMatchVerdict(totalScore);

  /// Whether Nadi Dosha is present (both have same Nadi).
  bool get hasNadiDosha => nadiScore == 0;

  /// Whether Bhakoot Dosha is present.
  bool get hasBhakootDosha => bhakootScore == 0;

  /// Returns a breakdown of all 8 Koots as a list of maps.
  List<Map<String, dynamic>> get breakdown => [
        {'name': 'Varna', 'score': varnaScore, 'maxScore': 1, 'description': 'Spiritual compatibility'},
        {'name': 'Vashya', 'score': vashyaScore, 'maxScore': 2, 'description': 'Mutual attraction'},
        {'name': 'Tara', 'score': taraScore, 'maxScore': 3, 'description': 'Destiny compatibility'},
        {'name': 'Yoni', 'score': yoniScore, 'maxScore': 4, 'description': 'Physical compatibility'},
        {'name': 'Graha Maitri', 'score': grahaMaitriScore, 'maxScore': 5, 'description': 'Mental compatibility'},
        {'name': 'Gana', 'score': ganaScore, 'maxScore': 6, 'description': 'Temperament compatibility'},
        {'name': 'Bhakoot', 'score': bhakootScore, 'maxScore': 7, 'description': 'Love & family harmony'},
        {'name': 'Nadi', 'score': nadiScore, 'maxScore': 8, 'description': 'Health & genetic compatibility'},
      ];

  @override
  List<Object?> get props => [
        groomNakshatra,
        brideNakshatra,
        varnaScore,
        vashyaScore,
        taraScore,
        yoniScore,
        grahaMaitriScore,
        ganaScore,
        bhakootScore,
        nadiScore,
        totalScore,
      ];

  @override
  String toString() =>
      'KundaliMatchResult(total: $totalScore/36, verdict: $verdict)';
}

/// The result of a Manglik (Mangal Dosha) compatibility check.
class ManglikCompatibility extends Equatable {
  const ManglikCompatibility({
    required this.isGroomManglik,
    required this.isBrideManglik,
    required this.isCompatible,
    required this.description,
  });

  /// Whether the groom has Mangal Dosha.
  final bool isGroomManglik;

  /// Whether the bride has Mangal Dosha.
  final bool isBrideManglik;

  /// Whether the match is compatible with respect to Mangal Dosha.
  final bool isCompatible;

  /// A human-readable explanation of the Manglik compatibility.
  final String description;

  @override
  List<Object?> get props => [
        isGroomManglik,
        isBrideManglik,
        isCompatible,
      ];

  @override
  String toString() =>
      'ManglikCompatibility(compatible: $isCompatible, '
      'groom: $isGroomManglik, bride: $isBrideManglik)';
}
