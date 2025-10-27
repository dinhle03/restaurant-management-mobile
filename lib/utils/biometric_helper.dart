import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../services/auth_service.dart';
import 'secure_storage.dart';
import '../utils/navigation_helper.dart';

class BiometricHelper {
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    final canCheck = await auth.canCheckBiometrics;
    final isDeviceSupported = await auth.isDeviceSupported();
    return canCheck && isDeviceSupported;
  }

  Future<void> authenticateAndLogin(BuildContext context) async {
    try {
      final creds = await SecureStorage.getCredentials();
      final email = creds['email'];
      final password = creds['password'];
      final enabled = creds['enabled'] == 'true';

      if (enabled != true || email == null || password == null) {
        print("⚠️ Không có dữ liệu để tự đăng nhập sinh trắc học");
        return;
      }

      final available = await isBiometricAvailable();
      if (!available) {
        print("⚠️ Thiết bị không hỗ trợ vân tay/Face ID");
        return;
      }

      final didAuth = await auth.authenticate(
        localizedReason: 'Xác thực để đăng nhập nhanh bằng vân tay / Face ID',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (didAuth) {
        print("✅ Xác thực thành công, tiến hành login lại bằng AuthService");
        final result = await AuthService().login(email, password);

        if (result['success'] == true) {
          await NavigationHelper.navigateByRole(context);
        } else {
          print("❌ Login tự động thất bại: ${result['message']}");
        }
      } else {
        print("❌ Người dùng huỷ hoặc không xác thực được");
      }
    } catch (e) {
      print("🚨 Lỗi khi xác thực sinh trắc học: $e");
    }
  }
}
