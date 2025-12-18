class UserModel {
  final String uid;
  final String email;
  final String nama;
  final String role; // 'admin', 'rt', 'warga'

  UserModel({
    required this.uid,
    required this.email,
    required this.nama,
    required this.role,
  });

  // Mengubah data dari Firebase (Map) menjadi Object Dart
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      nama: data['nama_lengkap'] ?? 'No Name',
      role: data['role'] ?? 'warga',
    );
  }

  // Mengubah Object Dart menjadi Map untuk dikirim ke Firebase
  Map<String, dynamic> toMap() {
    return {'uid': uid, 'email': email, 'nama_lengkap': nama, 'role': role};
  }
}

