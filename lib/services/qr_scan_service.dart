import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/qr_result_model.dart';

class QrScanService {
  /// 🔍 Gửi request xác thực QR và trả về QrResolveResult
  static Future<QrResolveResult> validateQr(String qrUrl) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null || token.isEmpty) {
      throw Exception("Không tìm thấy token người dùng.");
    }

    print("🔗 [QrScan] Gửi request xác thực bàn: $qrUrl");

    final response = await http.get(
      Uri.parse(qrUrl),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) {
      throw Exception("Mã QR không hợp lệ hoặc hết hạn.");
    }

    final data = jsonDecode(response.body);
    final result = QrResolveResult.fromJson(data);

    // Nếu xác thực thành công → Lưu TableId vào SharedPreferences
    if (result.isValid) {
      await prefs.setInt('table_id', result.tableId);
      print("✅ [QrScan] Lưu TableId: ${result.tableId}");
    }

    return result;
  }
}
