import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin/customer_list_screen.dart';
import 'admin/customer_rank_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = Colors.orange;
    final List<Map<String, dynamic>> adminItems = [
      {
        'title': 'Quản lý khách hàng',
        'icon': Icons.people_alt,
        'desc': 'Xem, thêm, sửa, xóa thông tin khách hàng',
      },
      {
        'title': 'Quản lý hạng khách hàng',
        'icon': Icons.star,
        'desc': 'Xem và chỉnh sửa các hạng thành viên của khách hàng',
      },
      {
        'title': 'Quản lý nhân viên',
        'icon': Icons.person_outline,
        'desc': 'Theo dõi và quản lý tài khoản nhân viên',
      },
      {
        'title': 'Quản lý thực đơn',
        'icon': Icons.restaurant_menu,
        'desc': 'Thêm, chỉnh sửa món ăn, giá, loại món',
      },
      {
        'title': 'Báo cáo & thống kê',
        'icon': Icons.bar_chart,
        'desc': 'Xem thống kê doanh thu, lượt đặt món',
      },
      {
        'title': 'Cài đặt hệ thống',
        'icon': Icons.settings,
        'desc': 'Tùy chỉnh thông tin và cấu hình hệ thống',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trang Quản Trị',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: mainColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Đăng xuất',
            onPressed: () => _logout(context),
          )
        ],
      ),
      backgroundColor: Colors.white,
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: adminItems.length,
        itemBuilder: (context, index) {
          final item = adminItems[index];
          return GestureDetector(
            onTap: () {
              // TODO: điều hướng sang màn hình tương ứng
              // Ví dụ: Navigator.pushNamed(context, '/customerList');
              if (item['title'] == 'Quản lý khách hàng') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CustomerListScreen()),
                );
              }
              if (item['title'] == 'Quản lý hạng khách hàng') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CustomerRankScreen()),
                );
              }
            },
            child: Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: mainColor.withOpacity(0.15),
                  radius: 28,
                  child: Icon(item['icon'], color: mainColor, size: 28),
                ),
                title: Text(
                  item['title'],
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 17),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    item['desc'],
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ),
                trailing:
                const Icon(Icons.arrow_forward_ios, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }
}