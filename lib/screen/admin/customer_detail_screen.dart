import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/customer.dart';

class CustomerDetailScreen extends StatelessWidget {
  final CustomerDTO customer;

  const CustomerDetailScreen({super.key, required this.customer});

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
    final primaryColor = Colors.deepOrangeAccent;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        title: const Text(
          "Chi tiết khách hàng",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Ảnh đại diện
            Hero(
              tag: customer.customerId ?? customer.email,
              child: CircleAvatar(
                radius: 65,
                backgroundColor: Colors.white,
                backgroundImage: NetworkImage(customer.fullImageUrl),
                onBackgroundImageError: (_, __) {},
              ),
            ),
            const SizedBox(height: 18),

            // Tên + hạng
            Text(
              customer.name,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              customer.email,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Thẻ hạng & điểm
            if (customer.rankName != null || customer.point != null)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.workspace_premium,
                            color: primaryColor, size: 28),
                        const SizedBox(width: 10),
                        Text(
                          customer.rankName ?? "Chưa có hạng",
                          style: TextStyle(
                            fontSize: 18,
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (customer.point != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${customer.point} điểm",
                          style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 25),

            // Card thông tin chi tiết
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _buildInfoRow(
                      Icons.phone, "Số điện thoại", customer.phoneNumber),
                  const Divider(height: 25, thickness: 0.7),
                  _buildInfoRow(Icons.cake, "Ngày sinh",
                      _formatDate(customer.dateOfBirth)),
                  const Divider(height: 25, thickness: 0.7),
                  _buildInfoRow(Icons.person, "Giới tính",
                      customer.gender == 1 ? "Nam" : "Nữ"),
                ],
              ),
            ),

            const SizedBox(height: 35),

            // Nút hành động
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              label: const Text(
                "Quay lại",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.deepOrangeAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.deepOrangeAccent),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
