// File ini menyimpan semua alamat backend di satu tempat.
// Kalau alamat server berubah, cukup ubah file ini saja.
class ApiConfig {
  // Alamat dasar API backend (diakhiri /api, tanpa garis miring di belakang).
  //
  // Pilih salah satu sesuai perangkat yang dipakai:
  // - Emulator Android : http://10.0.2.2:5000/api
  //   (10.0.2.2 adalah alamat khusus emulator untuk "localhost" komputer kita)
  // - HP asli (satu WiFi): http://IP_LAPTOP:5000/api
  //   contoh: http://192.168.1.10:5000/api
  // - Chrome / Windows desktop: http://localhost:5000/api
  //
  // Bisa diganti tanpa mengubah kode (dipakai saat build Netlify):
  //   flutter build web --release --dart-define=API_BASE_URL=https://<backend>/api
  static const String _override = String.fromEnvironment('API_BASE_URL');
  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    return 'http://localhost:5000/api';
  }

  // Port tetap untuk Flutter Web di Chrome.
  // Flutter Web memakai port ACAK setiap kali dijalankan, sehingga origin-nya
  // tidak terdaftar di CORS_ORIGINS backend dan browser memblokir request
  // (muncul pesan "Tidak dapat terhubung ke server").
  // Jalankan dengan port tetap ini:  flutter run -d chrome --web-port 5500
  // agar selalu cocok dengan CORS_ORIGINS di .env backend.
  static const int webPort = 5500;

  // Batas waktu menunggu respons server sebelum dianggap gagal.
  static const Duration timeout = Duration(seconds: 20);

  // Nama kunci untuk menyimpan token login di penyimpanan lokal HP.
  static const String tokenKey = 'access_token';
}