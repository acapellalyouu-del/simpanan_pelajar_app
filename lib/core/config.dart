/// demoMode = true: app jalan pakai data contoh (persis contoh di dokumen API SimPel v1).
/// Kalau akun uji dari admin bank sudah ada:
/// - demoMode = false
/// - apiBaseUrl = `http://<ip-server>:8000/api/v1` (lihat bagian 8 dokumen API:
///   ipconfig di komputer server; emulator Android pakai 10.0.2.2 ganti ip lokal)
class Config {
  static const bool demoMode = false;
  static const String apiBaseUrl = 'http://192.168.0.111:8000/api/v1';
}
