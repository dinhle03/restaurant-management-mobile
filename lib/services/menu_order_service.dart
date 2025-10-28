import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config_url.dart';
import '../models/menu_order.dart';

class MenuService {
  final String _endpoint = "${Config_URL.baseApiUrl}/MenuApi/GetAvailableMenus";

  Future<List<MenuOrderModel>> getAvailableMenus() async {
    try {
      // Lấy token từ SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("jwt_token");

      // Gửi request GET kèm token (nếu có)
      final response = await http.get(
        Uri.parse(_endpoint),
        headers: {
          "Content-Type": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => MenuOrderModel.fromJson(item)).toList();
      } else {
        throw Exception(
          "Không thể tải menu: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      throw Exception("Lỗi khi tải menu: $e");
    }
  }
}
