// Model data admin yang sedang login.
// Bentuknya mengikuti objek `user` dari jawaban POST /auth/login backend.
class AdminUser {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin' atau 'customer'
  final String status; // 'active', 'inactive', atau 'suspended'

  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  // Hanya akun dengan role 'admin' yang boleh memakai aplikasi ini.
  bool get isAdmin => role == 'admin';

  // Mengubah JSON dari backend menjadi objek AdminUser.
  // Tanda `?? ''` menjaga agar aplikasi tidak crash kalau ada kolom yang kosong.
  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
    );
  }

  // Kebalikannya: objek menjadi JSON, supaya bisa disimpan di HP
  // dan dibaca lagi saat aplikasi dibuka ulang.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'status': status,
    };
  }
}