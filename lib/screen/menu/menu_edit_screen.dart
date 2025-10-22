import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurantmanager/config/config_url.dart';

class MenuEditScreen extends StatefulWidget {
  final Map<String, dynamic> menu;
  const MenuEditScreen({super.key, required this.menu});

  @override
  State<MenuEditScreen> createState() => _MenuEditScreenState();
}

class _MenuEditScreenState extends State<MenuEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _detailCtrl;

  bool _isSaving = false;
  late final String apiUrl;
  late final String categoryUrl;

  List<Map<String, dynamic>> _categories = [];
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    apiUrl = "${Config_URL.baseApiUrl}/MenuApi";
    categoryUrl = "${Config_URL.baseApiUrl}/MenuCategoryApi";
    _nameCtrl = TextEditingController(text: widget.menu['menuName']);
    _detailCtrl = TextEditingController(text: widget.menu['detail'] ?? '');
    _fetchCategories();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('jwt_token');
    if (raw == null) return null;
    return raw.startsWith('Bearer ') ? raw : 'Bearer $raw';
  }

  Future<void> _fetchCategories() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final res = await http.get(Uri.parse(categoryUrl), headers: {'Authorization': token});

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          setState(() {
            _categories = data
                .map<Map<String, dynamic>>((e) => {
              "id": e["menuCategoryId"],
              "name": e["menuCategoryName"],
            })
                .toList();

            final match = _categories.firstWhere(
                  (c) => c['name'] == widget.menu['menuCategoryName'],
              orElse: () => _categories.first,
            );
            _selectedCategoryId = match['id'];
          });
        }
      } else {
        _showSnack("Không tải được loại món (${res.statusCode})");
      }
    } catch (e) {
      _showSnack("Lỗi khi tải loại món: $e");
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      _showSnack("Vui lòng chọn loại món ăn");
      return;
    }

    setState(() => _isSaving = true);
    try {
      final token = await _getToken();
      if (token == null) return;

      final id = widget.menu['menuId'];
      final body = {
        "menuId": id,
        "menuName": _nameCtrl.text.trim(),
        "detail": _detailCtrl.text.trim(),
        "menuCategoryId": _selectedCategoryId,
      };

      final res = await http.put(
        Uri.parse("$apiUrl/$id"),
        headers: {'Authorization': token, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (res.statusCode == 200) {
        _showSnack("✅ Cập nhật món ăn thành công!");
        Navigator.pop(context, true);
      } else {
        try {
          final err = jsonDecode(res.body);
          if (err is Map && err.containsKey('message')) {
            _showSnack("⚠️ ${err['message']}");
          } else {
            _showSnack("Lỗi ${res.statusCode}: ${res.body}");
          }
        } catch (_) {
          _showSnack("Lỗi ${res.statusCode}");
        }
      }
    } catch (e) {
      _showSnack("Lỗi: $e");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.orange),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.orange, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    const mainColor = Colors.orange;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      appBar: AppBar(
        title: const Text(
          "Chỉnh sửa món ăn",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: mainColor,
        centerTitle: true,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 25),
              Icon(Icons.fastfood_rounded, size: 90, color: Colors.orange.shade300),
              const SizedBox(height: 15),
              Text(
                "Cập nhật thông tin món ăn",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 35),

              // 🧾 Tên món ăn
              TextFormField(
                controller: _nameCtrl,
                decoration: _inputStyle("Tên món ăn", Icons.restaurant),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Không được để trống tên món";
                  }
                  if (v.trim().length < 5) {
                    return "Tên món phải từ 5 ký tự trở lên";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // 🧾 Dropdown chọn loại món ăn
              InputDecorator(
                decoration: _inputStyle("Loại món ăn", Icons.category_rounded),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedCategoryId,
                    hint: const Text("Chọn loại món ăn"),
                    isExpanded: true,
                    items: _categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat['id'],
                        child: Text(cat['name']),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedCategoryId = value),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 🧾 Mô tả
              TextFormField(
                controller: _detailCtrl,
                decoration: _inputStyle("Mô tả chi tiết", Icons.description_outlined),
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              // 🧾 Nút lưu thay đổi
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Icon(Icons.save, color: Colors.white),
                label: Text(
                  _isSaving ? "Đang lưu..." : "Lưu thay đổi",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
