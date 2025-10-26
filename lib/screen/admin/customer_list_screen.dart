import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';
import 'customer_add_screen.dart';
import 'customer_edit_screen.dart';
import 'customer_hidden_screen.dart';
import 'customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final CustomerService _customerService = CustomerService();
  final TextEditingController _searchController = TextEditingController();

  List<CustomerDTO> _customers = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalPages = 1;
  final int _pageSize = 10;
  String _searchQuery = "";
  Set<String> _hiddenCustomerIds = {};
  Timer? _debounce;

  final Color primaryColor = Colors.deepOrangeAccent;

  @override
  void initState() {
    super.initState();
    _loadHiddenCustomers();
    _fetchCustomers();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = _searchController.text.trim();
      if (query != _searchQuery) {
        _searchCustomers(query);
      }
    });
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

  Future<void> _fetchCustomers() async {
    setState(() => _isLoading = true);
    try {
      final result = await _customerService.getAllCustomers(
        search: _searchQuery,
        page: _currentPage,
        pageSize: _pageSize,
      );

      int totalItems = result.length < _pageSize ? result.length : 50;
      int totalPages = (totalItems / _pageSize).ceil();

      final visibleCustomers =
      result.where((c) => !_hiddenCustomerIds.contains(c.customerId)).toList();

      setState(() {
        _customers = visibleCustomers;
        _totalPages = totalPages;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải khách hàng: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchCustomers(String query) async {
    setState(() {
      _searchQuery = query;
      _currentPage = 1;
    });
    await _fetchCustomers();
  }

  Future<void> _softDeleteCustomer(String customerId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận"),
        content: const Text("Bạn có chắc muốn vô hiệu hoá tài khoản này không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Xác nhận")),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _hiddenCustomerIds.add(customerId));
      await _saveHiddenCustomers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tài khoản đã được vô hiệu hoá.")),
      );
      await _fetchCustomers();
    }
  }

  void _navigateToEdit(CustomerDTO customer) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerEditScreen(customer: customer, ranks: []),
      ),
    );
    if (result == true) await _fetchCustomers();
  }

  void _navigateToDetail(CustomerDTO customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerDetailScreen(customer: customer),
      ),
    );
  }

  Future<void> _navigateToAddCustomer() async {
    try {
      final ranks = await _customerService.getRanks();
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CustomerAddScreen(ranks: ranks),
        ),
      );
      if (result == true) await _fetchCustomers();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi tải danh sách hạng: $e')));
    }
  }

  Widget _buildPagination() {
    List<Widget> pageButtons = [];
    for (int i = 1; i <= _totalPages; i++) {
      pageButtons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton(
            onPressed: i == _currentPage
                ? null
                : () {
              setState(() => _currentPage = i);
              _fetchCustomers();
            },
            style: ElevatedButton.styleFrom(
              elevation: 0, // Không đổ bóng
              backgroundColor:
              i == _currentPage ? primaryColor : Colors.orange.shade50,
              foregroundColor: i == _currentPage ? Colors.white : Colors.black87,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: i == _currentPage ? primaryColor : Colors.orange.shade100,
                ),
              ),
            ),
            child: Text(i.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.transparent,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: pageButtons),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        title: const Text("Quản lý khách hàng",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_off_outlined),
            tooltip: 'Khách hàng bị vô hiệu hoá',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CustomerHiddenScreen()),
              ).then((value) async {
                await _loadHiddenCustomers();
                await _fetchCustomers();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Ô tìm kiếm đơn giản, hiện đại
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Tìm kiếm khách hàng...",
                filled: true,
                fillColor: Colors.white,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    _searchCustomers('');
                  },
                )
                    : null,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.orange.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
              ),
            ),
          ),

          // Danh sách khách hàng
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                : _customers.isEmpty
                ? const Center(
              child: Text(
                "Không có khách hàng nào",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
                : RefreshIndicator(
              color: primaryColor,
              onRefresh: () => _fetchCustomers(),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 90),
                itemCount: _customers.length,
                itemBuilder: (context, index) {
                  final customer = _customers[index];
                  final imageUrl =
                      '${customer.fullImageUrl}?v=${DateTime.now().millisecondsSinceEpoch}';

                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                            color: Colors.orange.shade100, width: 1)),
                    margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor:
                        Colors.orangeAccent.withOpacity(0.15),
                        backgroundImage: NetworkImage(imageUrl),
                      ),
                      title: Text(
                        customer.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${customer.email}\nHạng: ${customer.rankName ?? "Chưa có"} | Điểm: ${customer.point ?? 0}',
                          style: const TextStyle(
                            height: 1.4,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.grey),
                        onSelected: (value) {
                          if (value == 'detail') {
                            _navigateToDetail(customer);
                          } else if (value == 'edit') {
                            _navigateToEdit(customer);
                          } else if (value == 'delete') {
                            _softDeleteCustomer(customer.customerId ?? '');
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                              value: 'detail',
                              child: Row(
                                children: [
                                  Icon(Icons.visibility,
                                      size: 18, color: Colors.orangeAccent),
                                  SizedBox(width: 8),
                                  Text('Xem chi tiết'),
                                ],
                              )),
                          PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit,
                                      size: 18, color: Colors.orangeAccent),
                                  SizedBox(width: 8),
                                  Text('Sửa thông tin'),
                                ],
                              )),
                          PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.block,
                                      size: 18, color: Colors.redAccent),
                                  SizedBox(width: 8),
                                  Text('Vô hiệu hoá'),
                                ],
                              )),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Thanh phân trang (phẳng)
          if (!_isLoading && _customers.isNotEmpty) _buildPagination(),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddCustomer,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, size: 28),
        tooltip: 'Thêm khách hàng',
      ),
    );
  }
}
