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
    this.grants = Grants.none,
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

  /// What the person's role lets them do, read fresh from the role at sign-in
  /// and on every start-up.
  final Grants grants;

  /// What the Teacher app is for: a teacher's sign-in, made on the website's
  /// Teachers page.
  bool get isTeacher => actorType == 'user' && role == 'teacher';

  /// Whether the role allows any one of [wanted] (`myLessons.attendance`).
  /// This only decides what the app offers; the server is the guard.
  bool can(Iterable<String> wanted) => grants.allows(wanted);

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
      grants: Grants.fromJson(json['grants']),
    );
  }
}

/// A role's permissions: `<menu>.<action>` strings, or everything (the director).
/// The catalog is `ORG_PERMISSION_CATALOG` in the API's `@edu/contracts`.
class Grants {
  const Grants({required this.all, required this.permissions});

  static const none = Grants(all: false, permissions: {});

  final bool all;
  final Set<String> permissions;

  bool allows(Iterable<String> wanted) => all || wanted.any(permissions.contains);

  factory Grants.fromJson(Object? json) {
    if (json is! Map) return none;
    final permissions = json['permissions'];
    return Grants(
      all: json['all'] == true,
      permissions: permissions is List ? {for (final p in permissions) if (p is String) p} : const {},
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
