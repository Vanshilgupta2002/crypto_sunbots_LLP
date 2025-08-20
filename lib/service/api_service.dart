import 'dart:convert';
import 'package:http/http.dart' as http;
import '../database/database_helper.dart';
import '../models/crypto_model.dart';



class ApiService {
  // Correct base URL for CoinCap API v3
  static const String baseUrl = "https://rest.coincap.io/v3/assets";
  static const String apiKey = "f3e68dcd9a6be24d363f4009654c5a02864efc27af0e41ed1ccb7d61cd19973b";

  static Future<void> fetchAndStoreCryptos() async {
    final uri = Uri.parse(baseUrl);
    final response = await http.get(
      uri,
      headers: {"Authorization": "Bearer $apiKey"},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> list = data['data'] ?? [];

      await DBHelper.clearCryptos();
      for (var item in list) {
        Crypto crypto = Crypto.fromJson(item);
        await DBHelper.insertCrypto(crypto);
      }
    } else {
      // Throw a detailed error with status code
      throw Exception("Failed to load cryptos: HTTP ${response.statusCode}");
    }
  }
}
