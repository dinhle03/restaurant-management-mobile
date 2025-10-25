import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurantmanager/config/config_url.dart';

class DiscountAssignScreen extends StatefulWidget {
  const DiscountAssignScreen({super.key});

  @override
  State<DiscountAssignScreen> createState() => _DiscountAssignScreenState();
}

class _DiscountAssignScreenState extends State<DiscountAssignScreen> {
  // UI state
  bool _isLoading = false;

  // Chọn cuối cùng
  String? _selectedUserId;
  String? _selectedDiscountId;

  // Nguồn dữ liệu
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _discounts = [];

  // Controllers & Overlay cho USER
  final _userCtrl = TextEditingController();
  final GlobalKey _userFieldKey = GlobalKey();
  OverlayEntry? _userOverlay;
  List<Map<String, dynamic>> _userSuggestions = [];
  bool _userSearching = false;

  // Controllers & Overlay cho DISCOUNT
  final _discountCtrl = TextEditingController();
  final GlobalKey _discountFieldKey = GlobalKey();
  OverlayEntry? _discountOverlay;
  List<Map<String, dynamic>> _discountSuggestions = [];
  bool _discountSearching = false;

  // API
  late final String userApiUrl;
  late final String discountApiUrl;
  late final String assignApiUrl;

  @override
  void initState() {
    super.initState();
    userApiUrl = "${Config_URL.baseApiUrl}/CustomerApi/GetAllCustomer";
    discountApiUrl = "${Config_URL.baseApiUrl}/DiscountApi";
    assignApiUrl = "${Config_URL.baseApiUrl}/DiscountCustomerApi/assign";

    _fetchUsersAndDiscounts();

    // listeners realtime
    _userCtrl.addListener(_onUserChanged);
    _discountCtrl.addListener(_onDiscountChanged);
  }

  @override
  void dispose() {
    _userCtrl.removeListener(_onUserChanged);
    _discountCtrl.removeListener(_onDiscountChanged);
    _userCtrl.dispose();
    _discountCtrl.dispose();
    _removeUserOverlay();
    _removeDiscountOverlay();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('jwt_token');
    if (raw == null || raw.isEmpty) return null;
    return raw.startsWith('Bearer ') ? raw : 'Bearer $raw';
  }

  Future<void> _fetchUsersAndDiscounts() async {
    setState(() => _isLoading = true);
    try {
      final token = await _getToken();
      if (token == null) {
        _showSnack("⚠️ Chưa đăng nhập.");
        return;
      }
      final usersRes = await http.get(Uri.parse(userApiUrl), headers: {'Authorization': token});
      final discountsRes = await http.get(Uri.parse(discountApiUrl), headers: {'Authorization': token});

      if (usersRes.statusCode == 200 && discountsRes.statusCode == 200) {
        final usersData = jsonDecode(usersRes.body);
        final disData = jsonDecode(discountsRes.body);
        setState(() {
          _users = (usersData as List).map((e) => Map<String, dynamic>.from(e)).toList();
          _discounts = (disData as List).map((e) => Map<String, dynamic>.from(e)).toList();
          _userSuggestions = _users;         // hiển thị tất cả khi trống
          _discountSuggestions = _discounts; // hiển thị tất cả khi trống
        });
      } else {
        _showSnack("❌ Không thể tải dữ liệu (${usersRes.statusCode}/${discountsRes.statusCode})");
      }
    } catch (e) {
      _showSnack("⚠️ Lỗi tải dữ liệu: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ===== USER realtime =====
  void _onUserChanged() {
    final q = _userCtrl.text.trim().toLowerCase();
    setState(() => _userSearching = true);
    Future.microtask(() {
      final filtered = q.isEmpty
          ? _users
          : _users.where((u) {
        final name = (u['name'] ?? '').toString().toLowerCase();
        final email = (u['email'] ?? '').toString().toLowerCase();
        return name.contains(q) || email.contains(q);
      }).toList();
      _userSuggestions = filtered;
      _showUserOverlay();
      _userSearching = false;
      setState(() {});
    });
  }

  void _showUserOverlay() {
    _removeUserOverlay();
    final overlay = Overlay.of(context);
    if (overlay == null || _userFieldKey.currentContext == null) return;

    final box = _userFieldKey.currentContext!.findRenderObject() as RenderBox;
    final pos = box.localToGlobal(Offset.zero);

    _userOverlay = OverlayEntry(
      builder: (context) => Positioned(
        left: pos.dx,
        top: pos.dy + box.size.height + 4,
        width: box.size.width,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: _userSuggestions.map((u) {
                final display = (u['name'] ?? u['email'] ?? 'User').toString();
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.person, color: Colors.orange),
                  title: Text(display),
                  subtitle: u['email'] != null ? Text(u['email']) : null,
                  onTap: () {
                    setState(() {
                      _selectedUserId = u['customerId'] ?? u['id'];
                      _userCtrl.text = display;
                    });
                    _removeUserOverlay();
                    FocusScope.of(context).unfocus();
                  },
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_userOverlay!);
  }

  void _removeUserOverlay() {
    _userOverlay?.remove();
    _userOverlay = null;
  }

  // ===== DISCOUNT realtime =====
  void _onDiscountChanged() {
    final q = _discountCtrl.text.trim().toLowerCase();
    setState(() => _discountSearching = true);
    Future.microtask(() {
      final filtered = q.isEmpty
          ? _discounts
          : _discounts.where((d) {
        final name = (d['discountName'] ?? '').toString().toLowerCase();
        return name.contains(q);
      }).toList();
      _discountSuggestions = filtered;
      _showDiscountOverlay();
      _discountSearching = false;
      setState(() {});
    });
  }

  void _showDiscountOverlay() {
    _removeDiscountOverlay();
    final overlay = Overlay.of(context);
    if (overlay == null || _discountFieldKey.currentContext == null) return;

    final box = _discountFieldKey.currentContext!.findRenderObject() as RenderBox;
    final pos = box.localToGlobal(Offset.zero);

    _discountOverlay = OverlayEntry(
      builder: (context) => Positioned(
        left: pos.dx,
        top: pos.dy + box.size.height + 4,
        width: box.size.width,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: _discountSuggestions.map((d) {
                final name = (d['discountName'] ?? 'Không tên').toString();
                final cate = (d['discountCategory'] ?? '').toString();
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.local_offer, color: Colors.orange),
                  title: Text(name),
                  subtitle: cate.isNotEmpty ? Text(cate) : null,
                  onTap: () {
                    setState(() {
                      _selectedDiscountId = d['discountId'];
                      _discountCtrl.text = name;
                    });
                    _removeDiscountOverlay();
                    FocusScope.of(context).unfocus();
                  },
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_discountOverlay!);
  }

  void _removeDiscountOverlay() {
    _discountOverlay?.remove();
    _discountOverlay = null;
  }

  // Assign
  Future<void> _assignDiscount() async {
    if (_selectedUserId == null || _selectedDiscountId == null) {
      _showSnack("⚠️ Hãy chọn người dùng và mã giảm giá.");
      return;
    }
    setState(() => _isLoading = true);
    try {
      final token = await _getToken();
      if (token == null) {
        _showSnack("⚠️ Chưa đăng nhập.");
        return;
      }
      final res = await http.post(
        Uri.parse(assignApiUrl),
        headers: {'Authorization': token, 'Content-Type': 'application/json'},
        body: jsonEncode({
          "discountId": _selectedDiscountId,
          "customerId": _selectedUserId,
        }),
      );
      if (res.statusCode == 200) {
        _showSnack("✅ Gán mã thành công!");
      } else {
        _showSnack("❌ Lỗi (${res.statusCode}): ${res.body}");
      }
    } catch (e) {
      _showSnack("⚠️ Lỗi khi gán: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    const mainColor = Colors.orange;

    return GestureDetector(
      onTap: () {
        // chạm ra ngoài đóng dropdown
        _removeUserOverlay();
        _removeDiscountOverlay();
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFE0B2), Color(0xFFFFCC80), Color(0xFFFFB74D)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: mainColor))
                : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      ),
                      const Text(
                        "Gán mã giảm giá",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // CARD
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("🔸 Người dùng", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextField(
                            key: _userFieldKey,
                            controller: _userCtrl,
                            decoration: InputDecoration(
                              hintText: "Nhập tên hoặc email để tìm...",
                              prefixIcon: const Icon(Icons.person, color: Colors.orange),
                              suffixIcon: _userSearching
                                  ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                                  : const Icon(Icons.arrow_drop_down),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),

                          const Text("🎁 Mã giảm giá", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextField(
                            key: _discountFieldKey,
                            controller: _discountCtrl,
                            decoration: InputDecoration(
                              hintText: "Nhập tên mã để tìm...",
                              prefixIcon: const Icon(Icons.local_offer, color: Colors.orange),
                              suffixIcon: _discountSearching
                                  ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                                  : const Icon(Icons.arrow_drop_down),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _assignDiscount,
                              icon: const Icon(Icons.card_giftcard, color: Colors.white),
                              label: const Text("Gán mã giảm giá",
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: mainColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
