import 'json_types.dart';

class ClientAccount {
  const ClientAccount({
    required this.id,
    required this.admin,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.language,
  });

  final int id;
  final bool admin;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String language;

  factory ClientAccount.fromJson(JsonMap json) {
    final attributes = json.containsKey('attributes')
        ? asJsonMap(json['attributes'])
        : fractalAttributes(json);

    return ClientAccount(
      id: intValue(attributes['id']),
      admin: boolValue(attributes['admin']),
      username: attributes['username']?.toString() ?? '',
      email: attributes['email']?.toString() ?? '',
      firstName: attributes['first_name']?.toString() ?? '',
      lastName: attributes['last_name']?.toString() ?? '',
      language: attributes['language']?.toString() ?? '',
    );
  }

  String get displayName {
    final fullName = '$firstName $lastName'.trim();
    return fullName.isEmpty ? username : fullName;
  }
}
