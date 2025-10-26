import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';
import '../customer/customer_edit_screen_user.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final CustomerService _customerService = CustomerService();
  late Future<CustomerDTO> _customerFuture;

  @override
  void initState() {
    super.initState();
    _customerFuture = _customerService.getCustomerById();
  }

  Future<void> _refreshCustomer() async {
    setState(() {
      _customerFuture = _customerService.getCustomerById();
    });
  }

  void _goToEdit(CustomerDTO customer) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerEditScreen(customer: customer, ranks: []),
      ),
    );
    if (result == true) _refreshCustomer();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "Chưa cập nhật";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return "Không hợp lệ";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: FutureBuilder<CustomerDTO>(
        future: _customerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }

          final customer = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refreshCustomer,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(customer.fullImageUrl),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    customer.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _infoRow(Icons.email, "Email", customer.email),
                          _infoRow(Icons.phone, "Số điện thoại", customer.phoneNumber),
                          _infoRow(Icons.cake, "Ngày sinh", _formatDate(customer.dateOfBirth)),
                          _infoRow(Icons.person, "Giới tính", customer.gender == 1 ? "Nam" : "Nữ"),
                          _infoRow(Icons.star, "Điểm tích lũy", customer.point?.toString() ?? "0"),
                          _infoRow(Icons.workspace_premium, "Hạng thành viên", customer.rankName ?? "Chưa có"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _goToEdit(customer),
                    icon: const Icon(Icons.edit),
                    label: const Text("Chỉnh sửa thông tin"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}
