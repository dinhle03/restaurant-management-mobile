import 'package:flutter/material.dart';
import '../screen/customer/customer_profile_screen.dart';
import '../screen/userhome_screen.dart';
import '../screen/discount_screen.dart';
import '../screen/scanqr_screen.dart';
import '../screen/historyorder_screen.dart';
import '../screen/account_screen.dart';

/// Widget vỏ cho user sau khi đăng nhập:
/// - Chứa BottomNavigationBar 5 tab theo thứ tự yêu cầu
/// - Tab 1 là Trang chủ: dùng chính UserHomeScreen()
class UserMainScaffold extends StatefulWidget {
  const UserMainScaffold({super.key});

  @override
  State<UserMainScaffold> createState() => _UserMainScaffoldState();
}

class _UserMainScaffoldState extends State<UserMainScaffold> {
  int _currentIndex = 0;

  // Thứ tự đúng: Trang chủ, Ưu đãi, ScanQR, Lịch sử, Tôi
  late final List<Widget> _screens = const [
    UserHomeScreen(),
    DiscountScreen(),
    ScanQRScreen(),
    HistoryOrderScreen(),
    CustomerDetailScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Giữ nguyên trạng thái từng tab
      body: IndexedStack(index: _currentIndex, children: _screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home, color: Colors.orange),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer_outlined),
            activeIcon: Icon(Icons.local_offer, color: Colors.orange),
            label: 'Ưu đãi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            activeIcon: Icon(Icons.qr_code_scanner, color: Colors.orange),
            label: 'Scan QR',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history, color: Colors.orange),
            label: 'Lịch sử',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person, color: Colors.orange),
            label: 'Tôi',
          ),
        ],
      ),
    );
  }
}
