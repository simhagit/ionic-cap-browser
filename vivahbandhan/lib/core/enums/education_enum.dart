import 'package:json_annotation/json_annotation.dart';

/// Enum representing education levels commonly recognized in Indian context.
@JsonEnum(valueField: 'jsonValue')
enum Education {
  // -- School-level --

  @JsonValue('belowTenth')
  belowTenth('belowTenth', 'Below 10th'),

  @JsonValue('tenth')
  tenth('tenth', '10th (SSC / Matric)'),

  @JsonValue('twelfth')
  twelfth('twelfth', '12th (HSC / Intermediate)'),

  @JsonValue('diploma')
  diploma('diploma', 'Diploma'),

  // -- Undergraduate --

  @JsonValue('bachelorArts')
  bachelorArts('bachelorArts', 'B.A. (Bachelor of Arts)'),

  @JsonValue('bachelorScience')
  bachelorScience('bachelorScience', 'B.Sc. (Bachelor of Science)'),

  @JsonValue('bachelorCommerce')
  bachelorCommerce('bachelorCommerce', 'B.Com (Bachelor of Commerce)'),

  @JsonValue('bca')
  bca('bca', 'BCA (Bachelor of Computer Applications)'),

  @JsonValue('bba')
  bba('bba', 'BBA (Bachelor of Business Administration)'),

  @JsonValue('bTech')
  bTech('bTech', 'B.Tech / B.E. (Engineering)'),

  @JsonValue('bArch')
  bArch('bArch', 'B.Arch (Architecture)'),

  @JsonValue('bds')
  bds('bds', 'BDS (Dental Surgery)'),

  @JsonValue('mbbs')
  mbbs('mbbs', 'MBBS (Medicine)'),

  @JsonValue('bPharm')
  bPharm('bPharm', 'B.Pharm (Pharmacy)'),

  @JsonValue('llb')
  llb('llb', 'LLB (Law)'),

  @JsonValue('bEd')
  bEd('bEd', 'B.Ed (Education)'),

  @JsonValue('otherBachelors')
  otherBachelors('otherBachelors', 'Other Bachelor\'s Degree'),

  // -- Postgraduate --

  @JsonValue('masterArts')
  masterArts('masterArts', 'M.A. (Master of Arts)'),

  @JsonValue('masterScience')
  masterScience('masterScience', 'M.Sc. (Master of Science)'),

  @JsonValue('masterCommerce')
  masterCommerce('masterCommerce', 'M.Com (Master of Commerce)'),

  @JsonValue('mca')
  mca('mca', 'MCA (Master of Computer Applications)'),

  @JsonValue('mba')
  mba('mba', 'MBA (Master of Business Administration)'),

  @JsonValue('mTech')
  mTech('mTech', 'M.Tech / M.E. (Engineering)'),

  @JsonValue('md')
  md('md', 'MD / MS (Medicine)'),

  @JsonValue('llm')
  llm('llm', 'LLM (Master of Law)'),

  @JsonValue('mPharm')
  mPharm('mPharm', 'M.Pharm (Pharmacy)'),

  @JsonValue('mEd')
  mEd('mEd', 'M.Ed (Education)'),

  @JsonValue('pgDiploma')
  pgDiploma('pgDiploma', 'PG Diploma'),

  @JsonValue('otherMasters')
  otherMasters('otherMasters', 'Other Master\'s Degree'),

  // -- Doctoral / Research --

  @JsonValue('phd')
  phd('phd', 'Ph.D. (Doctorate)'),

  @JsonValue('mPhil')
  mPhil('mPhil', 'M.Phil'),

  @JsonValue('postDoctoral')
  postDoctoral('postDoctoral', 'Post-Doctoral'),

  // -- Professional --

  @JsonValue('ca')
  ca('ca', 'CA (Chartered Accountant)'),

  @JsonValue('cs')
  cs('cs', 'CS (Company Secretary)'),

  @JsonValue('icwa')
  icwa('icwa', 'ICWA / CMA (Cost Accountant)'),

  @JsonValue('cfa')
  cfa('cfa', 'CFA (Chartered Financial Analyst)'),

  @JsonValue('ias')
  ias('ias', 'IAS / IPS / IFS (Civil Services)'),

  // -- Other --

  @JsonValue('iti')
  iti('iti', 'ITI (Industrial Training)'),

  @JsonValue('polytechnic')
  polytechnic('polytechnic', 'Polytechnic'),

  @JsonValue('selfEmployedProfessional')
  selfEmployedProfessional('selfEmployedProfessional', 'Trade / Vocational'),

  @JsonValue('other')
  other('other', 'Other');

  const Education(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name for this education level.
  final String displayName;

  /// Whether this education level is at the postgraduate level or above.
  bool get isPostgraduate => [
        masterArts,
        masterScience,
        masterCommerce,
        mca,
        mba,
        mTech,
        md,
        llm,
        mPharm,
        mEd,
        pgDiploma,
        otherMasters,
        phd,
        mPhil,
        postDoctoral,
      ].contains(this);

  /// Whether this education level is a professional qualification.
  bool get isProfessional => [
        ca,
        cs,
        icwa,
        cfa,
        ias,
      ].contains(this);

  /// Returns the [Education] matching the given [jsonValue], or `null` if not found.
  static Education? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return Education.values.cast<Education?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
