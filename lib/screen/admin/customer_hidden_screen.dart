import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';

class CustomerHiddenScreen extends StatefulWidget {
  const CustomerHiddenScreen({super.key});

  @override
  State<CustomerHiddenScreen> createState() => _CustomerHiddenScreenState();
}

class _CustomerHiddenScreenState extends State<CustomerHiddenScreen> {
  final CustomerService _customerService = CustomerService();
  List<CustomerDTO> _hiddenCustomers = [];
  bool _isLoading = false;
  Set<String> _hiddenCustomerIds = {};

  final Color primaryColor = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadHiddenCustomers();
    _fetchHiddenCustomers();
  }

  Future<void> _loadHiddenCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final hiddenList = prefs.getStringList('hidden_customers') ?? [];
    setState(() => _hiddenCustomerIds = hiddenList.toSet());
  }

  Future<void> _saveHiddenCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('hidden_customers', _hiddenCustomerIds.toList());
  }

  Future<void> _fetchHiddenCustomers() async {
    setState(() => _isLoading = true);
    try {
      final allCustomers = await _customerService.getAllCustomers();
      final hiddenCustomers = allCustomers
          .where((c) => _hiddenCustomerIds.contains(c.customerId))
          .toList();
      setState(() => _hiddenCustomers = hiddenCustomers);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _unhideCustomer(String customerId) async {
    setState(() {
      _hiddenCustomerIds.remove(customerId);
      _hiddenCustomers.removeWhere((c) => c.customerId == customerId);
    });
    await _saveHiddenCustomers();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Khách hàng đã được khôi phục")),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Khách hàng bị vô hiệu hoá',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        backgroundColor: primaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hiddenCustomers.isEmpty
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined,
              size: 100, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'Không có khách hàng bị vô hiệu hoá',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      )
          : ListView.builder(
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: _hiddenCustomers.length,
        itemBuilder: (context, index) {
          final customer = _hiddenCustomers[index];
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(customer.fullImageUrl),
                onBackgroundImageError: (_, __) {},
              ),
              title: Text(
                customer.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Email: ${customer.email}\n'
                      'Hạng: ${customer.rankName ?? "Chưa có"}\n'
                      'Điểm: ${customer.point ?? 0}',
                  style: TextStyle(
                      color: Colors.grey.shade700, height: 1.4),
                ),
              ),
              trailing: IconButton(
                icon: Icon(Icons.restore, color: primaryColor, size: 28),
                tooltip: 'Khôi phục',
                onPressed: () =>
                    _unhideCustomer(customer.customerId ?? ''),
              ),
            ),
          );
        },
      ),
    );
  }
}
