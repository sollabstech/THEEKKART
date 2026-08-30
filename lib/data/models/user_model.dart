import '../../core/utils/parse.dart';

/// Customer profile. Firestore path: `users/{uid}`.
class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isComplete => name.trim().isNotEmpty && phone.trim().isNotEmpty;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserModel(
      uid: Parse.str(map['uid'], id ?? ''),
      name: Parse.str(map['name']),
      phone: Parse.str(map['phone']),
      email: Parse.strOrNull(map['email']),
      photoUrl: Parse.strOrNull(map['photoUrl']),
      createdAt: Parse.dateTime(map['createdAt']),
      updatedAt: Parse.dateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'email': email,
        'photoUrl': photoUrl,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  static UserModel empty() => UserModel(
        uid: '',
        name: '',
        phone: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
}
