import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/customer_rank.dart';
import '../../services/customer_service.dart';

class CustomerAddScreen extends StatefulWidget {
  final List<CustomerRank> ranks;

  const CustomerAddScreen({super.key, required this.ranks});

  @override
  State<CustomerAddScreen> createState() => _CustomerAddScreenState();
}

class _CustomerAddScreenState extends State<CustomerAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerService = CustomerService();

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  DateTime? _dob;
  int _gender = 0; // 0 = Nam, 1 = Nữ
  int? _selectedRankId;
  File? _imageFile;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _registerCustomer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày sinh')),
      );
      return;
    }
    if (_selectedRankId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn hạng khách hàng')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final dateOfBirth = _dob!.toIso8601String();

    try {
      final response = await _customerService.register(
        name: name,
        phoneNumber: phone,
        dateOfBirth: dateOfBirth,
        gender: _gender,
        rankId: _selectedRankId!,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        imageFile: _imageFile,
      );

      setState(() => _isLoading = false);

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo tài khoản thành công!')),
        );
        Navigator.pop(context, true); // quay lại màn danh sách
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Thất bại: ${response['body']?['message'] ?? 'Lỗi không xác định'}',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm khách hàng')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hình ảnh
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage:
                    _imageFile != null ? FileImage(_imageFile!) : null,
                    child: _imageFile == null
                        ? const Icon(Icons.camera_alt, size: 40)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Họ tên
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) =>
                v == null || v.isEmpty ? 'Nhập họ tên' : null,
              ),
              // Số điện thoại
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (v) =>
                v == null || v.isEmpty ? 'Nhập số điện thoại' : null,
              ),
              // Email (dùng làm username)
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) =>
                v == null || v.isEmpty ? 'Nhập email' : null,
              ),
              // Mật khẩu
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mật khẩu'),
                validator: (v) =>
                v == null || v.isEmpty ? 'Nhập mật khẩu' : null,
              ),
              // Xác nhận mật khẩu
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration:
                const InputDecoration(labelText: 'Xác nhận mật khẩu'),
                validator: (v) =>
                v != _passwordController.text ? 'Mật khẩu không khớp' : null,
              ),

              const SizedBox(height: 16),

              // Ngày sinh
              ListTile(
                title: Text(
                  _dob == null
                      ? 'Chọn ngày sinh'
                      : 'Ngày sinh: ${_dob!.day}/${_dob!.month}/${_dob!.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
              ),

              // Giới tính
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<int>(
                      value: 0,
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v!),
                      title: const Text('Nam'),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<int>(
                      value: 1,
                      groupValue: _gender,
                      onChanged: (v) => setState(() => _gender = v!),
                      title: const Text('Nữ'),
                    ),
                  ),
                ],
              ),

              // Hạng khách hàng
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Hạng khách hàng'),
                value: _selectedRankId,
                items: widget.ranks
                    .map((r) => DropdownMenuItem(
                  value: r.rankId,
                  child: Text(r.rankName),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedRankId = v),
                validator: (v) =>
                v == null ? 'Vui lòng chọn hạng khách hàng' : null,
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.person_add),
                  label: Text(_isLoading ? 'Đang xử lý...' : 'Tạo khách hàng'),
                  onPressed: _isLoading ? null : _registerCustomer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
