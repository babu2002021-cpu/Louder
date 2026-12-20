import '../models.dart';

/// Switch [useMock] to false once the backend (see louder-backend-design.md) is running.
const bool useMock = true;
const String baseUrl = 'https://api.louder.example'; // TODO: your server

class Api {
  // final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));

  Future<List<Host>> hosts({String? language}) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 400));
      const all = [
        Host('1', 'Priya', 6, 4.9, ['Tamil', 'English']),
        Host('2', 'Kavya', 8, 4.8, ['Tamil', 'Hindi']),
        Host('3', 'Meena', 5, 4.7, ['Tamil']),
        Host('4', 'Divya', 10, 5.0, ['Tamil', 'English']),
      ];
      return language == null ? all : all.where((h) => h.languages.contains(language)).toList();
    }
    // final r = await _dio.get('/hosts', queryParameters: {'online': true, 'lang': language});
    // return (r.data as List).map((e) => Host.fromJson(e)).toList();
    throw UnimplementedError();
  }

  List<CoinPack> packs() => const [
        CoinPack(50, 0, 4900), CoinPack(120, 10, 9900),
        CoinPack(300, 40, 24900), CoinPack(700, 120, 49900),
      ];
}
