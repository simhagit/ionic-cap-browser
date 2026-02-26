import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/profile/domain/entities/partner_preference.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';

/// Data-layer model that bridges [UserProfile] and Cloud Firestore.
///
/// This class provides:
/// * [fromFirestore] -- deserialises a Firestore [DocumentSnapshot] into a
///   [UserProfile] domain entity.
/// * [toFirestore] -- serialises a [UserProfile] into a `Map<String, dynamic>`
///   ready to be written to Firestore (with Firestore [Timestamp] values for
///   date fields).
///
/// The separation keeps Firestore-specific concerns (e.g. [Timestamp]
/// conversion) out of the domain layer.
class UserProfileModel {
  UserProfileModel._();

  // ════════════════════════════════════════════════════════════════════════
  // From Firestore
  // ════════════════════════════════════════════════════════════════════════

  /// Creates a [UserProfile] from a Firestore [DocumentSnapshot].
  ///
  /// Handles Firestore [Timestamp] -> [DateTime] conversion and maps
  /// stored string values back to their corresponding enum values.
  static UserProfile fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;

    return UserProfile(
      // -- Basic Info --
      uid: data['uid'] as String,
      profileId: data['profileId'] as String,
      fullName: data['fullName'] as String,
      dateOfBirth: _toDateTime(data['dateOfBirth']),
      age: data['age'] as int,
      gender: Gender.fromJsonValue(data['gender'] as String) ?? Gender.male,
      heightInCm: (data['heightInCm'] as num).toDouble(),
      weightInKg: (data['weightInKg'] as num?)?.toDouble(),
      maritalStatus:
          MaritalStatus.fromJsonValue(data['maritalStatus'] as String) ??
              MaritalStatus.neverMarried,
      numberOfChildren: data['numberOfChildren'] as int?,
      bodyType:
          BodyType.fromJsonValue(data['bodyType'] as String) ?? BodyType.average,
      complexion: Complexion.fromJsonValue(data['complexion'] as String) ??
          Complexion.fair,
      physicalStatus:
          PhysicalStatus.fromJsonValue(data['physicalStatus'] as String) ??
              PhysicalStatus.normal,

      // -- Religious & Community --
      religion:
          Religion.fromJsonValue(data['religion'] as String) ?? Religion.hindu,
      caste: data['caste'] as String,
      subCaste: data['subCaste'] as String,
      gothram: data['gothram'] as String?,
      casteNoBar: data['casteNoBar'] as bool? ?? false,
      motherTongue: data['motherTongue'] as String,
      dosham: data['dosham'] as String?,

      // -- Education & Career --
      education:
          Education.fromJsonValue(data['education'] as String) ?? Education.other,
      educationDetail: data['educationDetail'] as String,
      college: data['college'] as String?,
      occupation: data['occupation'] as String,
      employerName: data['employerName'] as String?,
      annualIncome:
          AnnualIncome.fromJsonValue(data['annualIncome'] as String) ??
              AnnualIncome.notSpecified,
      workingLocation: data['workingLocation'] as String?,

      // -- Location --
      country: data['country'] as String,
      state: data['state'] as String,
      city: data['city'] as String,
      nativePlace: data['nativePlace'] as String?,
      citizenship:
          Citizenship.fromJsonValue(data['citizenship'] as String) ??
              Citizenship.indian,
      residencyStatus:
          ResidencyStatus.fromJsonValue(data['residencyStatus'] as String?),

      // -- Family Details --
      familyType: FamilyType.fromJsonValue(data['familyType'] as String) ??
          FamilyType.nuclear,
      familyStatus:
          FamilyStatus.fromJsonValue(data['familyStatus'] as String) ??
              FamilyStatus.middleClass,
      familyValues:
          FamilyValues.fromJsonValue(data['familyValues'] as String) ??
              FamilyValues.moderate,
      fatherOccupation: data['fatherOccupation'] as String,
      motherOccupation: data['motherOccupation'] as String,
      brothers: data['brothers'] as int? ?? 0,
      brothersMarried: data['brothersMarried'] as int? ?? 0,
      sisters: data['sisters'] as int? ?? 0,
      sistersMarried: data['sistersMarried'] as int? ?? 0,
      familyDescription: data['familyDescription'] as String?,

      // -- Horoscope --
      horoscopeAvailable: data['horoscopeAvailable'] as bool? ?? false,
      rashi: data['rashi'] as String?,
      nakshatra: data['nakshatra'] as String?,
      pada: data['pada'] as String?,
      manglik: data['manglik'] as String?,
      birthTime: data['birthTime'] as String?,
      birthPlace: data['birthPlace'] as String?,

      // -- Lifestyle --
      diet: DietPreference.fromJsonValue(data['diet'] as String) ??
          DietPreference.vegetarian,
      smoking: SmokingHabit.fromJsonValue(data['smoking'] as String) ??
          SmokingHabit.no,
      drinking: DrinkingHabit.fromJsonValue(data['drinking'] as String) ??
          DrinkingHabit.no,

      // -- About --
      aboutMe: data['aboutMe'] as String? ?? '',
      partnerExpectations: data['partnerExpectations'] as String? ?? '',

      // -- Photos --
      photoUrls: _toStringList(data['photoUrls']),
      profilePhotoUrl: data['profilePhotoUrl'] as String?,
      photoPrivacy:
          PhotoPrivacy.fromJsonValue(data['photoPrivacy'] as String?) ??
              PhotoPrivacy.public_,

      // -- Verification --
      idVerified: data['idVerified'] as bool? ?? false,
      phoneVerified: data['phoneVerified'] as bool? ?? false,
      educationVerified: data['educationVerified'] as bool? ?? false,
      incomeVerified: data['incomeVerified'] as bool? ?? false,
      profileManagedByFamily: data['profileManagedByFamily'] as bool? ?? false,
      createdBy: CreatedBy.fromJsonValue(data['createdBy'] as String) ??
          CreatedBy.self_,

      // -- Partner Preferences --
      partnerPreference: data['partnerPreference'] != null
          ? PartnerPreference.fromJson(
              Map<String, dynamic>.from(data['partnerPreference'] as Map))
          : null,

      // -- Metadata --
      createdAt: _toDateTime(data['createdAt']),
      lastActive: _toDateTime(data['lastActive']),
      isPremium: data['isPremium'] as bool? ?? false,
      premiumTier: PremiumTier.fromJsonValue(data['premiumTier'] as String?),
      profileStatus:
          ProfileStatus.fromJsonValue(data['profileStatus'] as String?) ??
              ProfileStatus.incomplete,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // To Firestore
  // ════════════════════════════════════════════════════════════════════════

  /// Serialises a [UserProfile] into a Firestore-compatible map.
  ///
  /// [DateTime] fields are converted to Firestore [Timestamp] values, and
  /// enum fields are stored as their `jsonValue` strings.
  static Map<String, dynamic> toFirestore(
    UserProfile profile,
    SetOptions? options,
  ) {
    return <String, dynamic>{
      // -- Basic Info --
      'uid': profile.uid,
      'profileId': profile.profileId,
      'fullName': profile.fullName,
      'dateOfBirth': Timestamp.fromDate(profile.dateOfBirth),
      'age': profile.age,
      'gender': profile.gender.jsonValue,
      'heightInCm': profile.heightInCm,
      'weightInKg': profile.weightInKg,
      'maritalStatus': profile.maritalStatus.jsonValue,
      'numberOfChildren': profile.numberOfChildren,
      'bodyType': profile.bodyType.jsonValue,
      'complexion': profile.complexion.jsonValue,
      'physicalStatus': profile.physicalStatus.jsonValue,

      // -- Religious & Community --
      'religion': profile.religion.jsonValue,
      'caste': profile.caste,
      'subCaste': profile.subCaste,
      'gothram': profile.gothram,
      'casteNoBar': profile.casteNoBar,
      'motherTongue': profile.motherTongue,
      'dosham': profile.dosham,

      // -- Education & Career --
      'education': profile.education.jsonValue,
      'educationDetail': profile.educationDetail,
      'college': profile.college,
      'occupation': profile.occupation,
      'employerName': profile.employerName,
      'annualIncome': profile.annualIncome.jsonValue,
      'workingLocation': profile.workingLocation,

      // -- Location --
      'country': profile.country,
      'state': profile.state,
      'city': profile.city,
      'nativePlace': profile.nativePlace,
      'citizenship': profile.citizenship.jsonValue,
      'residencyStatus': profile.residencyStatus?.jsonValue,

      // -- Family Details --
      'familyType': profile.familyType.jsonValue,
      'familyStatus': profile.familyStatus.jsonValue,
      'familyValues': profile.familyValues.jsonValue,
      'fatherOccupation': profile.fatherOccupation,
      'motherOccupation': profile.motherOccupation,
      'brothers': profile.brothers,
      'brothersMarried': profile.brothersMarried,
      'sisters': profile.sisters,
      'sistersMarried': profile.sistersMarried,
      'familyDescription': profile.familyDescription,

      // -- Horoscope --
      'horoscopeAvailable': profile.horoscopeAvailable,
      'rashi': profile.rashi,
      'nakshatra': profile.nakshatra,
      'pada': profile.pada,
      'manglik': profile.manglik,
      'birthTime': profile.birthTime,
      'birthPlace': profile.birthPlace,

      // -- Lifestyle --
      'diet': profile.diet.jsonValue,
      'smoking': profile.smoking.jsonValue,
      'drinking': profile.drinking.jsonValue,

      // -- About --
      'aboutMe': profile.aboutMe,
      'partnerExpectations': profile.partnerExpectations,

      // -- Photos --
      'photoUrls': profile.photoUrls,
      'profilePhotoUrl': profile.profilePhotoUrl,
      'photoPrivacy': profile.photoPrivacy.jsonValue,

      // -- Verification --
      'idVerified': profile.idVerified,
      'phoneVerified': profile.phoneVerified,
      'educationVerified': profile.educationVerified,
      'incomeVerified': profile.incomeVerified,
      'profileManagedByFamily': profile.profileManagedByFamily,
      'createdBy': profile.createdBy.jsonValue,

      // -- Partner Preferences --
      'partnerPreference': profile.partnerPreference?.toJson(),

      // -- Metadata --
      'createdAt': Timestamp.fromDate(profile.createdAt),
      'lastActive': Timestamp.fromDate(profile.lastActive),
      'isPremium': profile.isPremium,
      'premiumTier': profile.premiumTier?.jsonValue,
      'profileStatus': profile.profileStatus.jsonValue,
    };
  }

  // ════════════════════════════════════════════════════════════════════════
  // Helpers
  // ════════════════════════════════════════════════════════════════════════

  /// Converts a Firestore [Timestamp] (or fallback [String]) to [DateTime].
  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    return DateTime.now();
  }

  /// Safely casts a dynamic list to `List<String>`.
  static List<String> _toStringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return <String>[];
  }
}
