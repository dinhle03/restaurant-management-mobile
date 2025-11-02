import 'package:flutter/material.dart';

class CustomerOrderScreen extends StatelessWidget {
  const CustomerOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Đơn hàng của bạn"),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "Trang CustomerOrder() — chưa có nội dung",
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
