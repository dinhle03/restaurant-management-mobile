import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config_url.dart';

class CartService {
  static const String _createCartEndpoint = "/CartApi/Create";

  /// 🧾 Tạo giỏ hàng mặc định sau khi xác thực bàn
  static Future<void> createCart() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    final userId = prefs.getString('user_id');
    final tableId = prefs.getInt('table_id');
    final baseUrl = Config_URL.baseApiUrl; // ✅ Lấy từ .env

    if (token == null || userId == null || tableId == null) {
      throw Exception("Thiếu thông tin tạo giỏ hàng (token/user/table).");
    }

    final url = Uri.parse("$baseUrl$_createCartEndpoint");
    final body = jsonEncode({
      "CartStatus": "Chưa xác nhận",
      "CustomerId": userId,
      "TableId": tableId
    });

    print("==========================================");
    print("🛒 [CartService] Gửi POST đến: $url");
    print("📦 Body: $body");
    print("🔑 Token (rút gọn): ${token.length > 20 ? token.substring(0, 20) + '...' : token}");
    print("==========================================");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: body,
    );

    print("📡 [Response] Status: ${response.statusCode}");
    print("📩 Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      print("✅ [CartService] Tạo giỏ hàng thành công!");
    } else {
      print("⚠️ [CartService] Lỗi tạo giỏ hàng: ${response.statusCode}");
      throw Exception("Không thể tạo giỏ hàng: ${response.body}");
    }
  }
}
