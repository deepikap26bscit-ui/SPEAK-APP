class UserAccount {
  const UserAccount({
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String passwordHash;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Learner';
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.first;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserAccount copyWith({
    String? name,
    String? email,
    String? passwordHash,
  }) {
    return UserAccount(
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        name: (json['name'] as String?) ?? 'Learner',
        email: ((json['email'] as String?) ?? '').trim().toLowerCase(),
        passwordHash: (json['passwordHash'] as String?) ?? '',
      );

  /// Lightweight salted digest for offline local demo accounts.
  /// Avoids storing raw plaintext passwords in SharedPreferences.
  static String hashPassword(String email, String password) {
    final input = 'speakora::${email.trim().toLowerCase()}::$password';
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      h1 ^= code;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 ^= (code + i * 31);
      h2 = (h2 * 0x27d4eb2d) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }
}

class AuthResult {
  const AuthResult.ok()
      : success = true,
        errorMessage = null;

  const AuthResult.fail(this.errorMessage) : success = false;

  final bool success;
  final String? errorMessage;
}
