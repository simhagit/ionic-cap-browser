import 'package:flutter_test/flutter_test.dart';
import 'package:vivahbandhan/core/utils/kundali_utils.dart';

void main() {
  // ===========================================================================
  // Nakshatra / Rashi lookups
  // ===========================================================================

  group('KundaliUtils.getRashi', () {
    test('Ashwini (0) maps to Mesha (0)', () {
      expect(KundaliUtils.getRashi(0), 0);
    });

    test('Rohini (3) maps to Vrishabha (1)', () {
      expect(KundaliUtils.getRashi(3), 1);
    });

    test('Pushya (7) maps to Karka (3)', () {
      expect(KundaliUtils.getRashi(7), 3);
    });

    test('Magha (9) maps to Simha (4)', () {
      expect(KundaliUtils.getRashi(9), 4);
    });

    test('Revati (26) maps to Meena (11)', () {
      expect(KundaliUtils.getRashi(26), 11);
    });

    test('all 27 Nakshatras return valid Rashi indices (0-11)', () {
      for (int i = 0; i < 27; i++) {
        final rashi = KundaliUtils.getRashi(i);
        expect(rashi, greaterThanOrEqualTo(0));
        expect(rashi, lessThan(12));
      }
    });
  });

  // ===========================================================================
  // 1. Varna Koot (max 1 point)
  // ===========================================================================

  group('KundaliUtils.calculateVarna', () {
    test('groom Brahmin, bride Shudra -> 1 (groom higher or equal)', () {
      // Ashwini(0) is Kshatriya(1), Bharani(1) is Shudra(3)
      // Kshatriya <= Shudra index -> groom higher -> 1
      expect(KundaliUtils.calculateVarna(0, 1), 1);
    });

    test('groom Shudra, bride Brahmin -> 0 (groom lower)', () {
      // Bharani(1)=Shudra(3), Ardra(5)=Brahmin(0)
      // 3 > 0 -> groom is lower -> 0
      expect(KundaliUtils.calculateVarna(1, 5), 0);
    });

    test('same Nakshatra gives same Varna -> 1', () {
      expect(KundaliUtils.calculateVarna(0, 0), 1);
    });

    test('score is always 0 or 1', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateVarna(g, b);
          expect(score == 0 || score == 1, isTrue,
              reason: 'Varna($g, $b) = $score should be 0 or 1');
        }
      }
    });
  });

  // ===========================================================================
  // 2. Vashya Koot (max 2 points)
  // ===========================================================================

  group('KundaliUtils.calculateVashya', () {
    test('same Rashi pair gives maximum score of 2', () {
      // Ashwini(0) and Bharani(1) both map to Mesha(0),
      // Mesha -> Chatushpad(2), same vashya => 2.
      expect(KundaliUtils.calculateVashya(0, 1), 2);
    });

    test('score is between 0 and 2', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateVashya(g, b);
          expect(score, greaterThanOrEqualTo(0));
          expect(score, lessThanOrEqualTo(2));
        }
      }
    });

    test('different Vashya types can give intermediate scores', () {
      // Ashwini(0)->Mesha(0)->Chatushpad(2)
      // Pushya(7)->Karka(3)->Jalchar(3)
      // Chatushpad vs Jalchar -> _vashyaMatrix[2][3] = 1
      expect(KundaliUtils.calculateVashya(0, 7), 1);
    });
  });

  // ===========================================================================
  // 3. Tara Koot (max 3 points)
  // ===========================================================================

  group('KundaliUtils.calculateTara', () {
    test('same Nakshatra gives full score (remainder 1 = Janma, auspicious)', () {
      // When same Nakshatra, diff is 0, remainder = (0 % 9) + 1 = 1 (Janma)
      // Both groom and bride get 1 (auspicious) -> 3
      expect(KundaliUtils.calculateTara(0, 0), 3);
    });

    test('score is 0, 1.5, or 3', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateTara(g, b);
          expect(
            score == 0 || score == 1.5 || score == 3,
            isTrue,
            reason: 'Tara($g, $b) = $score should be 0, 1.5, or 3',
          );
        }
      }
    });

    test('Ashwini(0) vs Krittika(2) has defined Tara value', () {
      final score = KundaliUtils.calculateTara(0, 2);
      expect(score, isNotNull);
      expect(score, greaterThanOrEqualTo(0));
    });
  });

  // ===========================================================================
  // 4. Yoni Koot (max 4 points)
  // ===========================================================================

  group('KundaliUtils.calculateYoni', () {
    test('same Nakshatra gives same Yoni -> 4 (maximum)', () {
      expect(KundaliUtils.calculateYoni(0, 0), 4);
    });

    test('Ashwini(Horse) vs Shatabhisha(Horse) -> 4 (same animal)', () {
      // Ashwini(0)->Horse(0), Shatabhisha(23)->Horse(0)
      expect(KundaliUtils.calculateYoni(0, 23), 4);
    });

    test('enemy Yonis give low score', () {
      // Serpent(3) vs Mongoose(12) -> 0 (sworn enemies)
      // Rohini(3)->Serpent, Mula(18)->Dog
      // Actually check: Serpent=3, Mongoose=12 -> _yoniMatrix[3][12]=0
      // Rohini(3)->Serpent(3), Purva Bhadrapada(24)->Lion(13)
      // Serpent vs Lion -> _yoniMatrix[3][13]=2
      // Let's find a sworn enemy pair: Cat(5) vs Rat(6) -> 0
      // Ashlesha(8)->Cat(5), Magha(9)->Rat(6)
      expect(KundaliUtils.calculateYoni(8, 9), 0);
    });

    test('score is between 0 and 4 (integer)', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateYoni(g, b);
          expect(score, greaterThanOrEqualTo(0));
          expect(score, lessThanOrEqualTo(4));
          // Yoni scores are integers in the matrix
          expect(score, equals(score.roundToDouble()));
        }
      }
    });
  });

  // ===========================================================================
  // 5. Graha Maitri Koot (max 5 points)
  // ===========================================================================

  group('KundaliUtils.calculateGrahaMaitri', () {
    test('same Rashi lord gives maximum 5', () {
      // Ashwini(0)->Mesha(0)->Mars(2), Bharani(1)->Mesha(0)->Mars(2)
      // Same lord -> _grahaMaitriMatrix[2][2] = 5
      expect(KundaliUtils.calculateGrahaMaitri(0, 1), 5);
    });

    test('enemy lords give low score', () {
      // Sun(0) vs Saturn(6) -> _grahaMaitriMatrix[0][6] = 0
      // Magha(9)->Simha(4)->Sun(0), Shatabhisha(23)->Kumbha(10)->Saturn(6)
      expect(KundaliUtils.calculateGrahaMaitri(9, 23), 0);
    });

    test('score is between 0 and 5', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateGrahaMaitri(g, b);
          expect(score, greaterThanOrEqualTo(0));
          expect(score, lessThanOrEqualTo(5));
        }
      }
    });
  });

  // ===========================================================================
  // 6. Gana Koot (max 6 points)
  // ===========================================================================

  group('KundaliUtils.calculateGana', () {
    test('same Gana gives maximum 6', () {
      // Ashwini(0)->Deva(0), Mrigashira(4)->Deva(0) -> _ganaMatrix[0][0]=6
      expect(KundaliUtils.calculateGana(0, 4), 6);
    });

    test('Deva groom and Manushya bride gives 6', () {
      // Deva(0) vs Manushya(1) -> _ganaMatrix[0][1]=6
      // Ashwini(0)->Deva, Bharani(1)->Manushya
      expect(KundaliUtils.calculateGana(0, 1), 6);
    });

    test('Manushya groom and Rakshasa bride gives 0', () {
      // _ganaMatrix[1][2]=0
      // Bharani(1)->Manushya, Ashlesha(8)->Rakshasa
      expect(KundaliUtils.calculateGana(1, 8), 0);
    });

    test('Rakshasa groom and Rakshasa bride gives 6', () {
      // _ganaMatrix[2][2]=6
      // Ashlesha(8)->Rakshasa, Magha(9)->Rakshasa
      expect(KundaliUtils.calculateGana(8, 9), 6);
    });

    test('score is one of {0, 1, 5, 6}', () {
      final validScores = {0.0, 1.0, 5.0, 6.0};
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateGana(g, b);
          expect(validScores.contains(score), isTrue,
              reason: 'Gana($g, $b) = $score not in {0, 1, 5, 6}');
        }
      }
    });
  });

  // ===========================================================================
  // 7. Bhakoot Koot (max 7 points)
  // ===========================================================================

  group('KundaliUtils.calculateBhakoot', () {
    test('same Rashi gives full 7 points (diff=0)', () {
      // Ashwini(0)->Mesha(0), Bharani(1)->Mesha(0) -> diff=0 -> 7
      expect(KundaliUtils.calculateBhakoot(0, 1), 7);
    });

    test('2/12 pair gives 0 (inauspicious)', () {
      // Need diff=1 or diff=11
      // Ashwini(0)->Mesha(0), Krittika(2)->Vrishabha(1)
      // diff = (1 - 0) % 12 = 1 -> 0
      expect(KundaliUtils.calculateBhakoot(0, 2), 0);
    });

    test('6/8 pair gives 0 (inauspicious)', () {
      // Need diff=5 or diff=7
      // Mesha(0) to Kanya(5) -> diff=5 -> 0
      // Ashwini(0)->Mesha(0), Hasta(12)->Kanya(5)
      expect(KundaliUtils.calculateBhakoot(0, 12), 0);
    });

    test('score is 0 or 7', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateBhakoot(g, b);
          expect(score == 0 || score == 7, isTrue,
              reason: 'Bhakoot($g, $b) = $score should be 0 or 7');
        }
      }
    });
  });

  // ===========================================================================
  // 8. Nadi Koot (max 8 points)
  // ===========================================================================

  group('KundaliUtils.calculateNadi', () {
    test('different Nadi gives full 8 points', () {
      // Ashwini(0)->Aadi(0), Bharani(1)->Madhya(1) -> different -> 8
      expect(KundaliUtils.calculateNadi(0, 1), 8);
    });

    test('same Nadi gives 0 (Nadi Dosha)', () {
      // Ashwini(0)->Aadi(0), Ardra(5)->Aadi(0) -> same -> 0
      expect(KundaliUtils.calculateNadi(0, 5), 0);
    });

    test('Nadi repeats every 3 Nakshatras', () {
      // Pattern: 0,1,2,2,1,0,0,1,2 repeating
      // Nakshatras 0 and 9 should have same Nadi
      expect(KundaliUtils.calculateNadi(0, 9), 0); // Both Aadi
      expect(KundaliUtils.calculateNadi(1, 10), 0); // Both Madhya
      expect(KundaliUtils.calculateNadi(2, 11), 0); // Both Antya
    });

    test('score is 0 or 8', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final score = KundaliUtils.calculateNadi(g, b);
          expect(score == 0 || score == 8, isTrue,
              reason: 'Nadi($g, $b) = $score should be 0 or 8');
        }
      }
    });
  });

  // ===========================================================================
  // Full Ashtakoot Milan
  // ===========================================================================

  group('KundaliUtils.calculateAshtakootScore', () {
    test('total score is sum of all 8 categories', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0, // Ashwini
        brideNakshatra: 7, // Pushya
      );

      final expectedTotal = result.varnaScore +
          result.vashyaScore +
          result.taraScore +
          result.yoniScore +
          result.grahaMaitriScore +
          result.ganaScore +
          result.bhakootScore +
          result.nadiScore;

      expect(result.totalScore, expectedTotal);
    });

    test('total score is between 0 and 36', () {
      for (int g = 0; g < 27; g++) {
        for (int b = 0; b < 27; b++) {
          final result = KundaliUtils.calculateAshtakootScore(
            groomNakshatra: g,
            brideNakshatra: b,
          );
          expect(result.totalScore, greaterThanOrEqualTo(0));
          expect(result.totalScore, lessThanOrEqualTo(36));
        }
      }
    });

    test('same Nakshatra pair has predictable scores', () {
      // Ashwini(0) vs Ashwini(0)
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0,
        brideNakshatra: 0,
      );

      // Varna: same -> 1
      expect(result.varnaScore, 1);
      // Vashya: same rashi vashya -> 2
      expect(result.vashyaScore, 2);
      // Tara: same star -> 3
      expect(result.taraScore, 3);
      // Yoni: same animal -> 4
      expect(result.yoniScore, 4);
      // Graha Maitri: same lord -> 5
      expect(result.grahaMaitriScore, 5);
      // Gana: same gana -> 6
      expect(result.ganaScore, 6);
      // Bhakoot: same rashi diff=0 -> 7
      expect(result.bhakootScore, 7);
      // Nadi: same nadi -> 0 (Nadi Dosha!)
      expect(result.nadiScore, 0);
      // Total: 1+2+3+4+5+6+7+0 = 28
      expect(result.totalScore, 28);
    });

    test('result contains correct Nakshatra and Rashi names', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 3, // Rohini
        brideNakshatra: 21, // Shravana
      );

      expect(result.groomNakshatraName, 'Rohini');
      expect(result.brideNakshatraName, 'Shravana');
      expect(result.groomRashiName, 'Vrishabha');
      expect(result.brideRashiName, 'Makara');
    });

    test('percentage is correctly calculated', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0,
        brideNakshatra: 0,
      );
      // Total is 28, percentage = (28/36) * 100
      expect(result.percentage, closeTo(77.78, 0.01));
    });

    // Known pair tests with expected scores
    test('Ashwini(0) groom + Pushya(7) bride - computed scores', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0,
        brideNakshatra: 7,
      );

      // Verify individual scores are in valid ranges
      expect(result.varnaScore, inInclusiveRange(0, 1));
      expect(result.vashyaScore, inInclusiveRange(0, 2));
      expect(result.taraScore, inInclusiveRange(0, 3));
      expect(result.yoniScore, inInclusiveRange(0, 4));
      expect(result.grahaMaitriScore, inInclusiveRange(0, 5));
      expect(result.ganaScore, inInclusiveRange(0, 6));
      expect(result.bhakootScore, inInclusiveRange(0, 7));
      expect(result.nadiScore, inInclusiveRange(0, 8));
      expect(result.totalScore, greaterThan(0));
    });

    test('Rohini(3) groom + Hasta(12) bride - cross-rashi match', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 3,
        brideNakshatra: 12,
      );

      // Rohini->Vrishabha->Venus, Hasta->Kanya->Mercury
      // Venus(5) vs Mercury(3) -> _grahaMaitriMatrix[5][3] = 5
      expect(result.grahaMaitriScore, 5);
      expect(result.totalScore, greaterThan(0));
    });

    test('Magha(9) groom + Anuradha(16) bride', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 9,
        brideNakshatra: 16,
      );

      // Magha->Simha, Anuradha->Vrishchika
      expect(result.groomRashiName, 'Simha');
      expect(result.brideRashiName, 'Vrishchika');
      // Verify Nadi: Magha(9)->Aadi(0), Anuradha(16)->Aadi(0) -> same -> 0
      expect(result.nadiScore, 0);
      expect(result.hasNadiDosha, isTrue);
    });

    test('Bharani(1) groom + Revati(26) bride - different Nadi -> 8', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 1,
        brideNakshatra: 26,
      );

      // Bharani(1)->Madhya(1), Revati(26)->Antya(2) -> different -> 8
      expect(result.nadiScore, 8);
      expect(result.hasNadiDosha, isFalse);
    });

    test('hasNadiDosha and hasBhakootDosha flags work correctly', () {
      // Find a pair with Bhakoot Dosha: 2/12 pair
      // Ashwini(0)->Mesha(0), Krittika(2)->Vrishabha(1) -> diff=1 -> Bhakoot=0
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0,
        brideNakshatra: 2,
      );
      expect(result.hasBhakootDosha, isTrue);
    });

    test('breakdown returns exactly 8 entries', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 5,
        brideNakshatra: 15,
      );

      expect(result.breakdown.length, 8);
      expect(result.breakdown[0]['name'], 'Varna');
      expect(result.breakdown[7]['name'], 'Nadi');
    });
  });

  // ===========================================================================
  // Manglik compatibility
  // ===========================================================================

  group('KundaliUtils.checkManglikCompatibility', () {
    test('both non-Manglik -> compatible', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: false,
        isBrideManglik: false,
      );

      expect(result.isCompatible, isTrue);
      expect(result.description, contains('Neither'));
    });

    test('both Manglik -> compatible (mutually cancelled)', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: true,
        isBrideManglik: true,
      );

      expect(result.isCompatible, isTrue);
      expect(result.description, contains('mutually cancelled'));
    });

    test('only groom Manglik -> not compatible', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: true,
        isBrideManglik: false,
      );

      expect(result.isCompatible, isFalse);
      expect(result.description, contains('Only the groom'));
    });

    test('only bride Manglik -> not compatible', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: false,
        isBrideManglik: true,
      );

      expect(result.isCompatible, isFalse);
      expect(result.description, contains('Only the bride'));
    });

    test('incompatible results suggest consulting astrologer', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: true,
        isBrideManglik: false,
      );

      expect(result.description, contains('Consult an astrologer'));
    });
  });

  // ===========================================================================
  // Verdict interpretation
  // ===========================================================================

  group('KundaliUtils.getMatchVerdict', () {
    test('score >= 32 is Excellent Match', () {
      expect(KundaliUtils.getMatchVerdict(32), 'Excellent Match');
      expect(KundaliUtils.getMatchVerdict(36), 'Excellent Match');
    });

    test('score 25-31 is Very Good Match', () {
      expect(KundaliUtils.getMatchVerdict(25), 'Very Good Match');
      expect(KundaliUtils.getMatchVerdict(31), 'Very Good Match');
    });

    test('score 18-24 is Good Match', () {
      expect(KundaliUtils.getMatchVerdict(18), 'Good Match (Recommended)');
      expect(KundaliUtils.getMatchVerdict(24), 'Good Match (Recommended)');
    });

    test('score 14-17 is Average Match', () {
      expect(
        KundaliUtils.getMatchVerdict(14),
        'Average Match (Acceptable with remedies)',
      );
      expect(
        KundaliUtils.getMatchVerdict(17),
        'Average Match (Acceptable with remedies)',
      );
    });

    test('score below 14 is Below Average', () {
      expect(KundaliUtils.getMatchVerdict(13), 'Below Average (Not Recommended)');
      expect(KundaliUtils.getMatchVerdict(0), 'Below Average (Not Recommended)');
    });
  });

  // ===========================================================================
  // Helper name methods
  // ===========================================================================

  group('KundaliUtils name helpers', () {
    test('getNadiName returns valid Nadi names', () {
      expect(KundaliUtils.getNadiName(0), contains('Aadi'));
      expect(KundaliUtils.getNadiName(1), contains('Madhya'));
      expect(KundaliUtils.getNadiName(2), contains('Antya'));
    });

    test('getGanaName returns valid Gana names', () {
      expect(KundaliUtils.getGanaName(0), contains('Deva'));
      expect(KundaliUtils.getGanaName(1), contains('Manushya'));
      expect(KundaliUtils.getGanaName(8), contains('Rakshasa'));
    });

    test('getYoniName returns valid animal names', () {
      expect(KundaliUtils.getYoniName(0), 'Horse');
      expect(KundaliUtils.getYoniName(1), 'Elephant');
    });

    test('getVarnaName returns valid Varna names', () {
      expect(KundaliUtils.getVarnaName(5), 'Brahmin'); // Ardra -> Brahmin
      expect(KundaliUtils.getVarnaName(0), 'Kshatriya'); // Ashwini -> Kshatriya
    });
  });

  // ===========================================================================
  // Equatable / toString
  // ===========================================================================

  group('KundaliMatchResult Equatable', () {
    test('two results with same data are equal', () {
      final a = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 5,
        brideNakshatra: 10,
      );
      final b = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 5,
        brideNakshatra: 10,
      );

      expect(a, equals(b));
    });

    test('two results with different data are not equal', () {
      final a = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 5,
        brideNakshatra: 10,
      );
      final b = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 5,
        brideNakshatra: 11,
      );

      expect(a, isNot(equals(b)));
    });

    test('toString contains total score', () {
      final result = KundaliUtils.calculateAshtakootScore(
        groomNakshatra: 0,
        brideNakshatra: 0,
      );
      expect(result.toString(), contains('28.0'));
    });
  });

  group('ManglikCompatibility Equatable', () {
    test('two results with same flags are equal', () {
      final a = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: true,
        isBrideManglik: true,
      );
      final b = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: true,
        isBrideManglik: true,
      );
      expect(a, equals(b));
    });

    test('toString contains compatibility status', () {
      final result = KundaliUtils.checkManglikCompatibility(
        isGroomManglik: false,
        isBrideManglik: false,
      );
      expect(result.toString(), contains('true'));
    });
  });
}
