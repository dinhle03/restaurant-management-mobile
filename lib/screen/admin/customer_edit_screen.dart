import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/customer.dart';
import '../../models/customer_rank.dart';
import '../../services/customer_service.dart';

class CustomerEditScreen extends StatefulWidget {
  final CustomerDTO customer;
  final List<CustomerRank> ranks;

  const CustomerEditScreen({
    super.key,
    required this.customer,
    required this.ranks,
  });

  @override
  State<CustomerEditScreen> createState() => _CustomerEditScreenState();
}

class _CustomerEditScreenState extends State<CustomerEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _pointController;
  late TextEditingController _dobController;
  late int _gender;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  final CustomerService _customerService = CustomerService();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer.name);
    _emailController = TextEditingController(text: widget.customer.email);
    _phoneController = TextEditingController(text: widget.customer.phoneNumber);
    _pointController =
        TextEditingController(text: widget.customer.point?.toString() ?? "0");
    _dobController = TextEditingController(
      text: widget.customer.dateOfBirth != null &&
          widget.customer.dateOfBirth!.isNotEmpty
          ? widget.customer.dateOfBirth!.split('T')[0]
          : '',
    );
    _gender = widget.customer.gender;
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  /// Chọn ngày sinh
  Future<void> _selectDateOfBirth() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 20));
    if (_dobController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(_dobController.text);
      } catch (_) {}
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('vi', 'VN'),
    );

    if (picked != null) {
      setState(() {
        _dobController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  ///  Tự động cập nhật hạng theo điểm
  void _updateRankByPoint() {
    final int point = int.tryParse(_pointController.text) ?? 0;

    if (widget.ranks.isEmpty) {
      widget.customer.rankId = 1;
      widget.customer.rankName = 'Không có hạng';
      return;
    }

    widget.ranks.sort((a, b) => (a.rankPoint).compareTo(b.rankPoint));

    final foundRank = widget.ranks.lastWhere(
          (r) => point >= (r.rankPoint ?? 0),
      orElse: () => widget.ranks.first,
    );

    widget.customer.rankId = foundRank.rankId;
    widget.customer.rankName = foundRank.rankName;
  }

  Future<void> _saveCustomer() async {
    try {
      if (!_formKey.currentState!.validate()) return;

      widget.customer.name = _nameController.text.trim();
      widget.customer.email = _emailController.text.trim();
      widget.customer.phoneNumber = _phoneController.text.trim();
      widget.customer.gender = _gender;
      widget.customer.point = int.tryParse(_pointController.text) ?? 0;
      widget.customer.dateOfBirth = _dobController.text;

      _updateRankByPoint();

      await _customerService.updateCustomer(widget.customer, _selectedImage);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật khách hàng thành công!")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      //debugPrint('[CustomerEditScreen] ❌ Lỗi: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Lỗi khi cập nhật: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sửa thông tin khách hàng")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Ảnh đại diện
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : NetworkImage(widget.customer.fullImageUrl)
                    as ImageProvider,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.blue),
                      onPressed: _pickImage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Họ và tên
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Họ và tên"),
                validator: (v) =>
                v == null || v.isEmpty ? "Không được để trống" : null,
              ),

              // Email (readonly)
              TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: const InputDecoration(labelText: "Email"),
              ),

              // Số điện thoại
              TextFormField(
                controller: _phoneController,
                decoration:
                const InputDecoration(labelText: "Số điện thoại"),
                validator: (v) =>
                v == null || v.isEmpty ? "Không được để trống" : null,
              ),

              const SizedBox(height: 12),

              // chọn ngày tháng năm sinh
              TextFormField(
                controller: _dobController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Ngày sinh (yyyy-MM-dd)",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDateOfBirth,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Giới tính
              Row(
                children: [
                  const Text("Giới tính: "),
                  Expanded(
                    child: RadioListTile<int>(
                      title: const Text("Nam"),
                      value: 1,
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v ?? 1),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<int>(
                      title: const Text("Nữ"),
                      value: 0,
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v ?? 0),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Điểm tích luỹ
              TextFormField(
                controller: _pointController,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: "Điểm tích luỹ"),
                onChanged: (v) => _updateRankByPoint(),
              ),

              const SizedBox(height: 24),

              // Nút lưu
              ElevatedButton.icon(
                onPressed: _saveCustomer,
                icon: const Icon(Icons.save),
                label: const Text("Lưu thay đổi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
