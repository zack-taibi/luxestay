/// User model representing an authenticated user
class User {
  final int? id;
  final String name;
  final String email;
  final String password; // stored as hash in production; plain for demo
  final String avatar;
  final String phone;
  final DateTime createdAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.avatar = '',
    this.phone = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Get user initials for avatar fallback
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }

  /// Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'avatar': avatar,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create from SQLite Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      avatar: map['avatar'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? avatar,
    String? phone,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Safe copy without password (for display)
  User toSafe() => copyWith(password: '');

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}

