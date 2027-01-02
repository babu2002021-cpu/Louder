import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../models.dart';
import 'api.dart';
import 'pay.dart';

class RealApi implements Api {
  final Dio _d = Dio(BaseOptions(
    baseUrl: kBaseUrl,
    connectTimeout: const Duration(seconds: 40),
    receiveTimeout: const Duration(seconds: 40),
  ));
  String? token;
  String role = 'user';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    role = p.getString('role') ?? 'user';
  }

  Future<dynamic> _c(String method, String path, {Object? body, Map<String, dynamic>? query}) async {
    try {
      final r = await _d.request(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: token == null ? null : {'Authorization': 'Bearer $token'}),
      );
      return r.data;
    } on DioException catch (e) {
      final d = e.response?.data;
      if (e.response?.statusCode == 401) token = null;
      throw ApiError(d is Map && d['error'] != null ? d['error'].toString() : 'Network problem. Server may be waking up, try again in a minute.');
    }
  }

  // ----- login -----
  Future<String?> sendOtp(String phone) async {
    final r = await _c('POST', '/auth/otp/send', body: {'phone': phone});
    return r['devOtp']?.toString();
  }

  Future<String> verifyOtp({required String phone, required String otp, required String role, required String name, required List<String> languages}) async {
    final r = await _c('POST', '/auth/otp/verify', body: {
      'phone': phone, 'otp': otp, 'role': role, 'name': name, 'adult': true, 'languages': languages,
    });
    token = r['token'] as String;
    this.role = r['user']['role'] as String;
    final p = await SharedPreferences.getInstance();
    await p.setString('token', token!);
    await p.setString('role', this.role);
    return this.role;
  }

  @override
  Future<void> logout() async {
    try { await _c('DELETE', '/me/fcm'); } catch (_) {}
    token = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('role');
  }

  // ----- data -----
  @override
  Future<Me> me() async {
    final r = await _c('GET', '/me');
    return Me(r['name'].toString(), (r['coins'] as num).toInt(), (r['earnings_paise'] as num).toInt(), (r['today_paise'] as num).toInt(), online: r['online'] == true);
  }

  @override
  Future<List<Host>> hosts(String? lang) async {
    final r = await _c('GET', '/hosts', query: lang == null ? null : {'lang': lang});
    return (r as List).map((e) => Host.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> topUp(CoinPack p) async {
    Map<String, dynamic> order;
    try {
      order = Map<String, dynamic>.from(await _c('POST', '/payments/order', body: {'packId': p.id}) as Map);
    } on ApiError catch (e) {
      // Razorpay is not switched on yet on the server: fall back to the free test top-up.
      if (e.message.contains('not configured')) {
        await _c('POST', '/dev/credit', body: {'packId': p.id});
        return;
      }
      rethrow;
    }
    final result = await PayService.pay(
      keyId: order['keyId'].toString(),
      orderId: order['orderId'].toString(),
      amountPaise: (order['amount'] as num).toInt(),
    );
    try {
      await _c('POST', '/payments/verify', body: result);
    } on ApiError {
      // The server also hears about the payment from Razorpay by itself.
      throw ApiError('Payment received. Your coins will appear within a minute. Pull down to refresh.');
    }
  }

  @override
  Future<List<LogItem>> history() async {
    final r = await _c('GET', '/calls/history');
    return (r as List).map((e) => LogItem(e['other'].toString(), '${e['minutes']} min · ${e['kind']}', e['label'].toString())).toList();
  }

  @override
  Future<String> kycStatus() async {
    final r = await _c('GET', '/host/kyc');
    return (r['status'] ?? 'pending').toString();
  }

  @override
  Future<void> setOnline(bool on) async {
    await _c('POST', '/host/online', body: {'online': on});
  }

  @override
  Future<List<PayoutItem>> payouts() async {
    final r = await _c('GET', '/host/earnings');
    return (r['payout_items'] as List)
        .map((e) => PayoutItem((e['amount_paise'] as num).toInt() ~/ 100, e['status'].toString()))
        .toList();
  }

  @override
  Future<String> savedUpi() async {
    final r = await _c('GET', '/host/earnings');
    return (r['upi_id'] ?? '').toString();
  }

  @override
  Future<void> withdraw({String? upiId}) async {
    await _c('POST', '/host/withdraw', body: {'upiId': upiId ?? ''});
  }

  // ----- calls -----
  @override
  Future<CallArgs> startCall(Host h, bool video) async {
    final r = await _c('POST', '/calls', body: {'hostId': h.id, 'kind': video ? 'video' : 'voice'});
    return CallArgs(callId: r['callId'].toString(), name: h.name, video: video, asHost: false, rate: h.coinsPerMin);
  }

  @override
  Future<IncomingCall?> incoming() async {
    final r = await _c('GET', '/host/incoming');
    final c = r['call'];
    if (c == null) return null;
    return IncomingCall(c['id'].toString(), c['caller'].toString(), c['kind'] == 'video');
  }

  @override
  Future<CallArgs> acceptCall(IncomingCall c) async {
    await _c('POST', '/calls/${c.callId}/accept');
    return CallArgs(callId: c.callId, name: c.caller, video: c.video, asHost: true, rate: 0);
  }

  @override
  Future<void> declineCall(IncomingCall c) async {
    await _c('POST', '/calls/${c.callId}/decline');
  }

  Future<void> registerPush(String fcmToken) async {
    await _c('POST', '/me/fcm', body: {'token': fcmToken});
  }

  Future<Map<String, dynamic>> callStatus(String id) async => Map<String, dynamic>.from(await _c('GET', '/calls/$id') as Map);
  Future<Map<String, dynamic>> callToken(String id) async => Map<String, dynamic>.from(await _c('POST', '/calls/$id/token') as Map);
  Future<Map<String, dynamic>> heartbeat(String id) async => Map<String, dynamic>.from(await _c('POST', '/calls/$id/heartbeat') as Map);
  Future<void> endCall(String id) async {
    await _c('POST', '/calls/$id/end');
  }
}
