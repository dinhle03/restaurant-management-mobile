import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 📦 Các màn hình quản lý
import 'package:restaurantmanager/screen/employee/employee_list_screen.dart';
import 'package:restaurantmanager/screen/menu_category/menu_category_list_screen.dart';
import 'package:restaurantmanager/screen/food_size/food_size_list_screen.dart';
import 'package:restaurantmanager/screen/menu/menu_list_screen.dart';
import 'package:restaurantmanager/screen/inventory/inventory_list_screen.dart';
import 'package:restaurantmanager/screen/discount/discount_list_screen.dart';
import 'package:restaurantmanager/screen/discount/discount_assign_screen.dart';

// 🧩 Quản lý khách hàng & Hạng khách hàng
import 'package:restaurantmanager/screen/customer/customer_list_screen.dart';
import 'package:restaurantmanager/screen/customer_rank/customer_rank_list_screen.dart';

// 🧠 Thêm mới: Trang theo dõi đơn hàng real-time (bếp)
import 'package:restaurantmanager/screen/order/order_received_screen.dart';

import '../payment/confirm_order_pay_bycash.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('jwt_token');
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = Colors.orange;

    final List<Map<String, dynamic>> adminItems = [
      {
        'title': 'Xác nhận thanh toán tiền mặt',
        'icon': Icons.attach_money_outlined,
        'desc': 'Xác nhận các đơn hàng trả tiền mặt',
        'route': const ConfirmOrderPayByCash(),
      },
      {
        'title': 'Theo dõi đơn hàng',
        'icon': Icons.notifications_active_outlined,
        'desc': 'Nhận đơn mới từ khách hàng',
        'route': const OrderReceivedScreen(),
      },
      {
        'title': 'Quản lý khách hàng',
        'icon': Icons.people_outline,
        'desc': 'Xem, thêm, sửa hoặc vô hiệu hoá khách hàng',
        'route': const CustomerListScreen(),
      },
      {
        'title': 'Quản lý hạng khách hàng',
        'icon': Icons.workspace_premium_outlined,
        'desc': 'Thiết lập và quản lý các hạng thành viên',
        'route': const CustomerRankScreen(),
      },
      {
        'title': 'Quản lý nhân viên',
        'icon': Icons.person_outline,
        'desc': 'Theo dõi và quản lý tài khoản nhân viên',
        'route': const EmployeeListScreen(),
      },
      {
        'title': 'Quản lý loại món ăn',
        'icon': Icons.fastfood,
        'desc': 'Xem, thêm, sửa, xóa các loại món ăn trong hệ thống',
        'route': const MenuCategoryListScreen(),
      },
      {
        'title': 'Quản lý kích cỡ món ăn',
        'icon': Icons.rice_bowl,
        'desc': 'Thêm, chỉnh sửa hoặc xóa các kích cỡ (size) món ăn',
        'route': const FoodSizeListScreen(),
      },
      {
        'title': 'Quản lý thực đơn',
        'icon': Icons.restaurant_menu,
        'desc': 'Thêm, chỉnh sửa món ăn, giá, loại món',
        'route': const MenuListScreen(),
      },
      {
        'title': 'Quản lý kho',
        'icon': Icons.inventory_2_outlined,
        'desc': 'Xem và điều chỉnh số lượng món ăn trong kho',
        'route': const InventoryListScreen(),
      },
      {
        'title': 'Quản lý mã giảm giá',
        'icon': Icons.discount_rounded,
        'desc': 'Tạo, chỉnh sửa, xóa và theo dõi mã khuyến mãi',
        'route': const DiscountListScreen(),
      },
      {
        'title': 'Gán mã giảm giá cho người dùng',
        'icon': Icons.card_giftcard,
        'desc': 'Thêm mã khuyến mãi cho khách hàng cụ thể',
        'route': const DiscountAssignScreen(),
      },
      {
        'title': 'Báo cáo & thống kê',
        'icon': Icons.bar_chart,
        'desc': 'Xem thống kê doanh thu, lượt đặt món',
        'route': null,
      },
      {
        'title': 'Cài đặt hệ thống',
        'icon': Icons.settings,
        'desc': 'Tùy chỉnh thông tin và cấu hình hệ thống',
        'route': null,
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
              if (item['route'] != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item['route']),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Tính năng "${item['title']}" đang phát triển',
                    ),
                  ),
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
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    item['desc'],
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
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
