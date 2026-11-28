/// The signed-in person, as `GET /auth/me` describes them.
///
/// Read by hand rather than generated: it is a handful of fields, and the
/// API's own types (`@edu/contracts`) are TypeScript, which nothing here can
/// import. The wire format is camelCase, as everywhere in the API.
class Account {
  const Account({
    required this.id,
    required this.actorType,
    required this.fullName,
    required this.phone,
    required this.mustChangePassword,
    required this.isDirector,
    this.organizationId,
    this.role,
    this.language,
    this.theme,
    this.organization,
  });

  final String id;

  /// `user` (a member of an organization) or `admin` (the platform's own).
  final String actorType;
  final String? organizationId;
  final String fullName;

  /// The sign-in phone, as the API keeps it: `+998901234567`.
  final String phone;

  /// A password someone else made (a teacher's first sign-in, a reset): the
  /// app asks for a new one before anything else.
  final bool mustChangePassword;

  /// `admin`, `member` or `teacher` for an organization's people.
  final String? role;

  /// The organization's one unrestricted account.
  final bool isDirector;

  /// `uz`, `ru` or `en`; null until the person picks one.
  final String? language;

  /// `light` or `dark`; null until the person picks one.
  final String? theme;

  /// Null for a platform admin, who belongs to no organization.
  final Organization? organization;

  /// What the Teacher app is for: a teacher's sign-in, made on the website's
  /// Teachers page.
  bool get isTeacher => actorType == 'user' && role == 'teacher';

  factory Account.fromJson(Map<String, dynamic> json) {
    final org = json['organization'];
    return Account(
      id: json['id'] as String,
      actorType: json['actorType'] as String,
      organizationId: json['organizationId'] as String?,
      fullName: json['fullName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      mustChangePassword: json['mustChangePassword'] == true,
      role: json['role'] as String?,
      isDirector: json['isDirector'] == true,
      language: json['language'] as String?,
      theme: json['theme'] as String?,
      organization: org is Map<String, dynamic> ? Organization.fromJson(org) : null,
    );
  }
}

class Organization {
  const Organization({required this.id, required this.name, required this.type, required this.status});

  final String id;
  final String name;

  /// `course_center` or `private_school`: they have different teacher screens.
  final String type;

  /// `active` or `suspended`.
  final String status;

  bool get isSchool => type == 'private_school';

  factory Organization.fromJson(Map<String, dynamic> json) => Organization(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        type: json['type'] as String? ?? 'course_center',
        status: json['status'] as String? ?? 'active',
      );
}
