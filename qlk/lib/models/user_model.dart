class User {
  final int id;
  final String username;
  final String namaLengkap;
  final String role;
  final String? nisn;

  User({
    required this.id,
    required this.username,
    required this.namaLengkap,
    required this.role,
    this.nisn,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      role: json['role'] ?? 'siswa',
      nisn: json['nisn'],
    );
  }

  bool get isGuru => role == 'guru';
  bool get isSiswa => role == 'siswa';
}