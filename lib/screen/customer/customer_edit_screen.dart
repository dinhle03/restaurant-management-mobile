import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';

class CustomerEditScreen extends StatefulWidget {
  final CustomerDTO customer;

  const CustomerEditScreen({super.key, required this.customer, required List ranks});

  @override
  State<CustomerEditScreen> createState() => _CustomerEditScreenState();
}

class _CustomerEditScreenState extends State<CustomerEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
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
    _dobController = TextEditingController(
      text: widget.customer.dateOfBirth != null && widget.customer.dateOfBirth!.isNotEmpty
          ? widget.customer.dateOfBirth!.split('T')[0] // cắt phần giờ nếu có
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

  Future<void> _selectDate() async {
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
        _dobController.text = picked.toIso8601String().split('T')[0]; // chỉ lấy yyyy-MM-dd
      });
    }
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    widget.customer.name = _nameController.text;
    widget.customer.email = _emailController.text;
    widget.customer.phoneNumber = _phoneController.text;
    widget.customer.gender = _gender;
    widget.customer.dateOfBirth = _dobController.text;

    try {
      await _customerService.updateCustomer(widget.customer, _selectedImage);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cập nhật khách hàng thành công!")),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e")),
        );
      }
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
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Họ và tên"),
                validator: (v) =>
                v == null || v.isEmpty ? "Không được để trống" : null,
              ),
              TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Số điện thoại"),
                validator: (v) =>
                v == null || v.isEmpty ? "Không được để trống" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dobController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Ngày sinh",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDate,
                  ),
                ),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 20),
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
