enum UserRole { customer, pharmacy, admin }

extension UserRoleX on UserRole {
  String get value => name;

  static UserRole fromString(String? v) {
    switch (v) {
      case 'pharmacy':
        return UserRole.pharmacy;
      case 'admin':
        return UserRole.admin;
      case 'customer':
      default:
        return UserRole.customer;
    }
  }
}
