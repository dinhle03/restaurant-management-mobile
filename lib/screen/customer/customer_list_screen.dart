import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<dynamic> _customers = [];
  bool _isLoading = false;

  // 🔧 URL API
  final String apiUrl = "http://10.0.2.2:5231/api/CustomerApi/GetAllCustomer";

  // 🔹 Phân trang FE
  int _page = 1;
  final int _pageSize = 8;

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
  }

  Future<void> _fetchCustomers({String? search}) async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final uri = Uri.parse(
        "$apiUrl${(search != null && search.isNotEmpty) ? '?search=$search' : ''}",
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          setState(() => _customers = data);
        } else if (data['data'] != null) {
          setState(() => _customers = data['data']);
        } else {
          setState(() => _customers = []);
        }
      } else {
        _showSnack("Không thể tải dữ liệu (${response.statusCode})");
      }
    } catch (e) {
      _showSnack("Lỗi tải dữ liệu: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _deleteCustomer(String userId, String name) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final uri =
    Uri.parse("http://10.0.2.2:5231/api/CustomerApi/DeleteCustomer?userId=$userId");

    final res = await http.delete(uri, headers: {'Authorization': 'Bearer $token'});
    if (res.statusCode == 200) {
      setState(() {
        _customers.removeWhere(
                (u) => (u['id']?.toString() ?? u['userId']?.toString()) == userId);
      });
      _showSnack("Đã xóa khách hàng $name");
    } else {
      _showSnack("Xóa thất bại: ${res.body}");
    }
  }

  Future<void> _confirmDelete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text("Bạn có chắc muốn xóa khách hàng '$name'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xóa"),
          ),
        ],
      ),
    ) ??
        false;
    if (ok) _deleteCustomer(id, name);
  }

  void _showDetail(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Chi tiết khách hàng"),
        content: Text(
          "Tên: ${user['fullName'] ?? 'Không rõ'}\n"
              "Email: ${user['email'] ?? 'Không có'}\n"
              "SĐT: ${user['phoneNumber'] ?? 'Không có'}",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng"))
        ],
      ),
    );
  }

  void _showUpdate(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cập nhật khách hàng"),
        content: Text("Chức năng cập nhật thông tin cho '${user['fullName']}' (chưa triển khai)."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng")),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _pagedCustomers {
    final start = (_page - 1) * _pageSize;
    final end = (_page * _pageSize).clamp(0, _customers.length);
    return _customers.sublist(start, end);
  }

  int get _totalPages => (_customers.length / _pageSize).ceil().clamp(1, 999999);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Quản lý khách hàng",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add),
        label: const Text("Thêm tài khoản"),
        onPressed: () {
          _showSnack("Tính năng thêm khách hàng (sẽ làm sau)");
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: "Tìm kiếm khách hàng...",
                prefixIcon: const Icon(Icons.search, color: Colors.orange),
                filled: true,
                fillColor: Colors.orange.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.orange),
                ),
              ),
              onSubmitted: (val) => _fetchCustomers(search: val),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                : _customers.isEmpty
                ? const Center(child: Text("Không có dữ liệu khách hàng"))
                : ListView.builder(
              itemCount: _pagedCustomers.length,
              itemBuilder: (_, i) {
                final user = _pagedCustomers[i];
                final id = user['id']?.toString() ?? user['userId']?.toString() ?? '';
                final name = user['fullName'] ?? 'Không rõ';
                final email = user['email'] ?? '';

                return GestureDetector(
                  onLongPress: () => _showUpdate(user),
                  child: Dismissible(
                    key: Key(id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.redAccent,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) => _confirmDelete(id, name),
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(email),
                        trailing: IconButton(
                          icon: const Icon(Icons.info_outline, color: Colors.orange),
                          onPressed: () => _showDetail(user),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_customers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Wrap(
                spacing: 6,
                children: List.generate(_totalPages, (index) {
                  final pageNum = index + 1;
                  final active = pageNum == _page;
                  return ElevatedButton(
                    onPressed: () => setState(() => _page = pageNum),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: active ? Colors.orange : Colors.grey.shade200,
                      foregroundColor: active ? Colors.white : Colors.black,
                    ),
                    child: Text(pageNum.toString()),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
