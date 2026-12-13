import 'package:dio/dio.dart';

import 'config.dart';
import 'models.dart';
import 'token_store.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException(super.message);
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final TokenStore _store = TokenStore();

  Future<bool> hasSession() async => await _store.read() != null;

  Future<void> login(String username, String password) async {
    if (Config.demoMode) {
      await _store.save('demo-token');
      return;
    }
    final response = await _request(
      () => _dio.post('/auth/login', data: {'username': username, 'password': password}),
    );
    final token = response['token'] as String;
    await _store.save(token);
  }

  Future<void> logout() async {
    final token = await _store.read();
    if (!Config.demoMode && token != null) {
      try {
        await _dio.post(
          '/auth/logout',
          options: Options(headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
        );
      } catch (_) {
        // Token mungkin sudah tidak valid; tetap bersihkan sesi lokal.
      }
    }
    await _store.clear();
  }

  Future<StudentProfile> me() async {
    if (Config.demoMode) return _demoProfile;
    final token = await _store.read();
    final response = await _request(
      () => _dio.get('/me', options: Options(headers: _authHeaders(token))),
    );
    return StudentProfile.fromJson((response['data'] as Map).cast<String, dynamic>());
  }

  Future<TransactionsPage> transactions(int page) async {
    if (Config.demoMode) return _demoTransactions(page);
    final token = await _store.read();
    final response = await _request(
      () => _dio.get(
        '/transactions',
        queryParameters: {'page': page},
        options: Options(headers: _authHeaders(token)),
      ),
    );
    return TransactionsPage.fromJson(response);
  }

  Future<StudentProfile> updateProfile(Map<String, dynamic> fields) async {
    if (Config.demoMode) return _demoProfile;
    final token = await _store.read();
    final response = await _request(
      () => _dio.patch(
        '/me',
        data: fields,
        options: Options(headers: _authHeaders(token)),
      ),
    );
    return StudentProfile.fromJson((response['data'] as Map).cast<String, dynamic>());
  }

  Future<ThemeInfo> theme() async {
    if (Config.demoMode) return _demoTheme;
    final token = await _store.read();
    final response = await _request(
      () => _dio.get('/theme', options: Options(headers: _authHeaders(token))),
    );
    return ThemeInfo.fromJson((response['data'] as Map).cast<String, dynamic>());
  }

  Map<String, String> _authHeaders(String? token) {
    return {
      'Authorization': 'Bearer ${token ?? ''}',
      'Accept': 'application/json',
    };
  }

  Future<Map<String, dynamic>> _request(Future<Response<dynamic>> Function() send) async {
    try {
      final response = await send();
      return (response.data as Map).cast<String, dynamic>();
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    final serverMessage = data is Map && data['message'] is String ? data['message'] as String : null;

    if (status == 401) {
      return UnauthorizedException(serverMessage ?? 'Sesi berakhir, silakan masuk lagi.');
    }
    if (serverMessage != null) {
      return ApiException(serverMessage);
    }
    if (status == 429) {
      return ApiException('Terlalu banyak percobaan. Coba lagi sebentar lagi.');
    }
    if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
      return ApiException('Tidak bisa terhubung ke server.');
    }
    return ApiException('Terjadi kesalahan. Coba lagi.');
  }

  // Data contoh persis mengikuti contoh di dokumen API SimPel v1.
  static const StudentProfile _demoProfile = StudentProfile(
    nis: '1234567890',
    fullName: 'Siswa 1234567890',
    className: 'Kelas 7A',
    academicYear: '2026/2027',
    account: SavingsAccount(
      accountNumber: '001000001',
      balance: 125000.25,
      currentStreak: 3,
      longestStreak: 5,
    ),
  );

  static const ThemeInfo _demoTheme = ThemeInfo(code: 'default', name: 'Default');

  TransactionsPage _demoTransactions(int page) {
    final items = _demoTransactionsAll();
    const perPage = 15;
    final start = (page - 1) * perPage;
    final end = start + perPage < items.length ? start + perPage : items.length;
    final pageItems = start >= items.length ? <TransactionItem>[] : items.sublist(start, end);
    return TransactionsPage(
      items: pageItems,
      currentPage: page,
      lastPage: (items.length / perPage).ceil(),
      total: items.length,
    );
  }

  List<TransactionItem> _demoTransactionsAll() {
    // Dua transaksi pertama = contoh persis dari dokumen (urutan terbaru dulu).
    final items = <TransactionItem>[
      TransactionItem(
        referenceNumber: 'TRX-20261209103000-AB12CD',
        type: 'withdrawal',
        amount: 25000.25,
        balanceAfter: 125000.25,
        notes: 'Jajan mingguan',
        transactedAt: DateTime.utc(2026, 12, 9, 10, 30),
        recordedBy: 'Ibu Sari Bendahara',
      ),
      TransactionItem(
        referenceNumber: 'TRX-20261209100000-XY99ZZ',
        type: 'deposit',
        amount: 150000.50,
        balanceAfter: 150000.50,
        notes: null,
        transactedAt: DateTime.utc(2026, 12, 9, 10, 0),
        recordedBy: 'Ibu Sari Bendahara',
      ),
    ];

    // 30 transaksi lama (15 pasang setor-tarik) biar totalnya 32 dan
    // last_page jadi 3, sama seperti contoh meta di dokumen.
    final older = <TransactionItem>[];
    var balance = 0.0; // saldo tepat sebelum setoran besar 10:00 di atas
    final firstDay = DateTime.utc(2026, 11, 9, 9, 0);
    for (var i = 0; i < 30; i++) {
      final isDeposit = i.isEven;
      final amount = 50000.0 + (i ~/ 2) * 1000;
      balance = isDeposit ? balance + amount : balance - amount;
      final time = firstDay.add(Duration(days: i));
      final tanggal = '${time.year}${time.month.toString().padLeft(2, '0')}${time.day.toString().padLeft(2, '0')}090000';
      older.add(TransactionItem(
        referenceNumber: 'TRX-$tanggal-OL${(i + 1).toString().padLeft(4, '0')}',
        type: isDeposit ? 'deposit' : 'withdrawal',
        amount: amount.toDouble(),
        balanceAfter: balance,
        notes: isDeposit ? null : 'Penarikan tunai',
        transactedAt: time,
        recordedBy: 'Ibu Sari Bendahara',
      ));
    }
    items.addAll(older.reversed);
    return items;
  }
}
