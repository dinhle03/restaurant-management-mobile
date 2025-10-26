import 'package:flutter/material.dart';
import '../model/table.dart';
import '../services/table_service.dart';
import '../config/config_url.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late Future<List<TableModel>> _tablesFuture;
  final TableService _tableService = TableService();
  final List<String> _statusOptions = ["Trống", "Đang sử dụng"];

  @override
  void initState() {
    super.initState();
    _refreshTableList();
  }

  void _refreshTableList() {
    setState(() {
      _tablesFuture = _tableService.getTables();
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Dialog for Creating a new table
  void _showCreateTableDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController seatsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tạo bàn mới'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tên bàn'),
              autofocus: true,
            ),
            TextField(
              controller: seatsController,
              decoration: const InputDecoration(labelText: 'Số ghế'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final String name = nameController.text;
              final int? seats = int.tryParse(seatsController.text);

              if (name.isNotEmpty && seats != null && seats > 0) {
                try {
                  await _tableService.createTable(name, seats);
                  Navigator.pop(context);
                  _refreshTableList();
                } catch (e) {
                  Navigator.pop(context);
                  _showErrorDialog("Lỗi khi tạo bàn: ${e.toString()}");
                }
              } else {
                 _showErrorDialog("Tên bàn không được để trống và số ghế phải là một số lớn hơn 0.");
              }
            },
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
  }

  // Dialog for Updating an existing table
  void _showUpdateTableDialog(TableModel table) {
    final TextEditingController nameController = TextEditingController(text: table.tableName);
    final TextEditingController seatsController = TextEditingController(text: table.numberOfSeats.toString());
    String currentStatus = table.tableStatus;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cập nhật bàn: ${table.tableName}'),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên bàn'),
                   autofocus: true,
                ),
                TextField(
                  controller: seatsController,
                  decoration: const InputDecoration(labelText: 'Số ghế'),
                  keyboardType: TextInputType.number,
                ),
                DropdownButtonFormField<String>(
                  value: currentStatus,
                  decoration: const InputDecoration(labelText: 'Trạng thái'),
                  items: _statusOptions.map((String status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      currentStatus = newValue!;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final String newName = nameController.text;
              final int? newSeats = int.tryParse(seatsController.text);

              if (newName.isNotEmpty && newSeats != null && newSeats > 0) {
                 final updatedTable = table.copyWith(
                  tableName: newName,
                  numberOfSeats: newSeats,
                  tableStatus: currentStatus,
                );
                try {
                  await _tableService.updateTable(updatedTable);
                  Navigator.pop(context);
                  _refreshTableList();
                } catch (e) {
                   Navigator.pop(context);
                  _showErrorDialog("Lỗi khi cập nhật bàn: ${e.toString()}");
                }
              } else {
                _showErrorDialog("Tên bàn không được để trống và số ghế phải là một số lớn hơn 0.");
              }
            },
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    );
  }

  // Dialog for Deleting a table
  void _showDeleteConfirmDialog(TableModel table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa bàn ${table.tableName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await _tableService.deleteTable(table.tableId);
                Navigator.pop(context);
                _refreshTableList();
              } catch (e) {
                Navigator.pop(context);
                _showErrorDialog("Lỗi khi xóa bàn: ${e.toString()}");
              }
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  // Dialog for showing QR Code
  void _showQrCodeDialog(String qrCodePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Image.network(
          Config_URL.baseUrl + qrCodePath,
          errorBuilder: (context, error, stackTrace) => const Center(child: Text("Không thể tải mã QR")),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý bàn'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tạo bàn mới',
            onPressed: _showCreateTableDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại danh sách',
            onPressed: _refreshTableList,
          ),
        ],
      ),
      body: FutureBuilder<List<TableModel>>(
        future: _tablesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Không có bàn nào.'));
          }

          final tables = snapshot.data!;
          return SingleChildScrollView(
             scrollDirection: Axis.vertical,
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Tên bàn')),
                    DataColumn(label: Text('Số ghế')),
                    DataColumn(label: Text('Trạng thái')),
                    DataColumn(label: Text('Chủ bàn')),
                    DataColumn(label: Text('Mã QR')),
                    DataColumn(label: Text('Hành động')),
                  ],
                  rows: tables.map((table) {
                    return DataRow(
                      cells: [
                        DataCell(Text(table.tableName)),
                        DataCell(Text(table.numberOfSeats.toString())),
                        DataCell(Text(table.tableStatus)),
                        // TODO: Fetch customer name from ID
                        DataCell(Text(table.ownerTable ?? '')),
                        DataCell(
                          (table.qrCodePath != null && table.qrCodePath!.isNotEmpty)
                              ? IconButton(
                                  icon: const Icon(Icons.qr_code_2),
                                  tooltip: 'Xem mã QR',
                                  onPressed: () => _showQrCodeDialog(table.qrCodePath!),
                                )
                              : ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      await _tableService.createQr(table.tableId);
                                      _refreshTableList();
                                    } catch (e) {
                                       _showErrorDialog("Lỗi khi tạo mã QR: ${e.toString()}");
                                    }
                                  },
                                  child: const Text('Tạo QR'),
                                ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                tooltip: 'Cập nhật',
                                onPressed: () => _showUpdateTableDialog(table),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                tooltip: 'Xóa',
                                onPressed: () => _showDeleteConfirmDialog(table),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
