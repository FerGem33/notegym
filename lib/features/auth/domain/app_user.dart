/// The signed-in account, independent of Firebase.
class AppUser {
  const AppUser({required this.id, this.email, this.displayName});

  final String id;
  final String? email;

  /// Null if saving the name failed during registration.
  final String? displayName;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, email, displayName);
}
