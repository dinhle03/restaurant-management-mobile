import 'package:flutter/material.dart';

class CustomerPayByCash extends StatelessWidget {
  const CustomerPayByCash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        title: const Text(
          "Thanh toán bằng tiền mặt",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "Màn hình xác nhận thanh toán bằng tiền mặt",
          style: TextStyle(fontSize: 16, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
