class UserAddress {
  const UserAddress({
    required this.address,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  final String address;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  String get full => '$address, $city, $state $postalCode, $country';

  factory UserAddress.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const UserAddress(
        address: '',
        city: '',
        state: '',
        postalCode: '',
        country: '',
      );
    }
    return UserAddress(
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'address': address,
    'city': city,
    'state': state,
    'postalCode': postalCode,
    'country': country,
  };
}

class UserCompany {
  const UserCompany({
    required this.name,
    required this.title,
    required this.department,
  });

  final String name;
  final String title;
  final String department;

  factory UserCompany.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const UserCompany(name: '', title: '', department: '');
    }
    return UserCompany(
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      department: json['department'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'title': title,
    'department': department,
  };
}

class UserHair {
  const UserHair({required this.color, required this.type});

  final String color;
  final String type;

  factory UserHair.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const UserHair(color: '', type: '');
    }
    return UserHair(
      color: json['color'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'color': color, 'type': type};
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.username,
    required this.image,
    required this.age,
    required this.gender,
    required this.birthDate,
    required this.bloodGroup,
    required this.height,
    required this.weight,
    required this.eyeColor,
    required this.hair,
    required this.address,
    required this.company,
    required this.university,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String username;
  final String image;
  final int age;
  final String gender;
  final String birthDate;
  final String bloodGroup;
  final double height;
  final double weight;
  final String eyeColor;
  final UserHair hair;
  final UserAddress address;
  final UserCompany company;
  final String university;

  String get fullName => '$firstName $lastName'.trim();

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      username: username,
      image: image,
      age: age,
      gender: gender,
      birthDate: birthDate,
      bloodGroup: bloodGroup,
      height: height,
      weight: weight,
      eyeColor: eyeColor,
      hair: hair,
      address: address,
      company: company,
      university: university,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int? ?? 0,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      username: json['username'] as String? ?? '',
      image: json['image'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      gender: json['gender'] as String? ?? '',
      birthDate: json['birthDate'] as String? ?? '',
      bloodGroup: json['bloodGroup'] as String? ?? '',
      height: (json['height'] as num?)?.toDouble() ?? 0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      eyeColor: json['eyeColor'] as String? ?? '',
      hair: UserHair.fromJson(json['hair'] as Map<String, dynamic>?),
      address: UserAddress.fromJson(json['address'] as Map<String, dynamic>?),
      company: UserCompany.fromJson(json['company'] as Map<String, dynamic>?),
      university: json['university'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'username': username,
    'image': image,
    'age': age,
    'gender': gender,
    'birthDate': birthDate,
    'bloodGroup': bloodGroup,
    'height': height,
    'weight': weight,
    'eyeColor': eyeColor,
    'hair': hair.toJson(),
    'address': address.toJson(),
    'company': company.toJson(),
    'university': university,
  };
}

class UsersPage {
  const UsersPage({
    required this.users,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<UserProfile> users;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + users.length < total;

  factory UsersPage.fromJson(Map<String, dynamic> json) {
    final raw = json['users'] as List<dynamic>? ?? const [];
    return UsersPage(
      users: raw
          .map((item) => UserProfile.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? raw.length,
      skip: json['skip'] as int? ?? 0,
      limit: json['limit'] as int? ?? raw.length,
    );
  }

  Map<String, dynamic> toJson() => {
    'users': users.map((u) => u.toJson()).toList(),
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}
