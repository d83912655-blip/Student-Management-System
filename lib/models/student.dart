class Student {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String address;

  Student({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.address,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'address': address,
      };

  factory Student.fromMap(Map<String, dynamic> m) => Student(
        id: m['id'] as int?,
        name: m['name'] as String,
        email: m['email'] as String,
        password: m['password'] as String,
        phone: m['phone'] as String? ?? '',
        address: m['address'] as String? ?? '',
      );

  Student copyWith({String? phone, String? address}) => Student(
        id: id,
        name: name,
        email: email,
        password: password,
        phone: phone ?? this.phone,
        address: address ?? this.address,
      );
}
