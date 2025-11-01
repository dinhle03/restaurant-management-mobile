import 'package:flutter/material.dart';
import '../../config/config_url.dart';
import '../../model/table.dart';
import '../../services/table_service.dart';

class TableCrudScreen extends StatefulWidget {
  const TableCrudScreen({super.key});

  @override
  State<TableCrudScreen> createState() => _TableCrudScreenState();
}

class _TableCrudScreenState extends State<TableCrudScreen> {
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Lỗi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  // 🟧 Dialog: Tạo bàn mới
  void _showCreateTableDialog() {
    final nameCtrl = TextEditingController();
    final seatCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🪑 Tạo bàn mới',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên bàn',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: seatCtrl,
              decoration: const InputDecoration(
                labelText: 'Số ghế',
                border: OutlineInputBorder(),
              ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFA500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final name = nameCtrl.text;
              final int? seats = int.tryParse(seatCtrl.text);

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
                _showErrorDialog("Tên bàn không được để trống và số ghế phải hợp lệ.");
              }
            },
            child: const Text('Tạo', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 🟧 Dialog: Cập nhật bàn
  void _showUpdateTableDialog(TableModel table) {
    final nameCtrl = TextEditingController(text: table.tableName);
    final seatCtrl = TextEditingController(text: table.numberOfSeats.toString());
    String status = table.tableStatus;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '✏️ Cập nhật: ${table.tableName}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tên bàn',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: seatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Số ghế',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(
                    labelText: 'Trạng thái',
                    border: OutlineInputBorder(),
                  ),
                  items: _statusOptions.map((s) {
                    return DropdownMenuItem(value: s, child: Text(s));
                  }).toList(),
                  onChanged: (newValue) => setState(() => status = newValue!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFA500),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final newName = nameCtrl.text;
              final int? newSeats = int.tryParse(seatCtrl.text);

              if (newName.isNotEmpty && newSeats != null && newSeats > 0) {
                final updatedTable = table.copyWith(
                  tableName: newName,
                  numberOfSeats: newSeats,
                  tableStatus: status,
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
                _showErrorDialog("Tên bàn hoặc số ghế không hợp lệ.");
              }
            },
            child: const Text('Cập nhật', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 🟧 Dialog: Xóa bàn
  void _showDeleteConfirmDialog(TableModel table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🗑️ Xác nhận xóa', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Bạn có chắc muốn xóa bàn "${table.tableName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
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
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 🟧 Dialog: QR Code
  void _showQrCodeDialog(String qrPath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('📱 Mã QR'),
        content: Image.network(
          Config_URL.baseUrl + qrPath,
          errorBuilder: (_, __, ___) =>
          const Center(child: Text("Không thể tải mã QR")),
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

  // 🧱 UI chính
  @override
  Widget build(BuildContext context) {
    const mainColor = Color(0xFFFFA500);
    const bgColor = Color(0xFFFFF7F2);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'Quản lý bàn',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 3,
        backgroundColor: mainColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            tooltip: 'Tạo bàn mới',
            onPressed: _showCreateTableDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Tải lại danh sách',
            onPressed: _refreshTableList,
          ),
        ],
      ),
      body: FutureBuilder<List<TableModel>>(
        future: _tablesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: mainColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Chưa có bàn nào.', style: TextStyle(fontSize: 16)),
            );
          }

          final tables = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];
              final hasQr = table.qrCodePath != null && table.qrCodePath!.isNotEmpty;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: mainColor.withOpacity(0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // QR bên trái
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: hasQr ? () => _showQrCodeDialog(table.qrCodePath!) : null,
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: hasQr ? Colors.white : mainColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: hasQr ? mainColor.withOpacity(0.6) : Colors.grey.shade400,
                              width: 1.3,
                            ),
                          ),
                          child: hasQr
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              Config_URL.baseUrl + table.qrCodePath!,
                              fit: BoxFit.cover,
                            ),
                          )
                              : Center(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.qr_code, color: Colors.white, size: 18),
                              label: const Text(
                                'Tạo QR',
                                style: TextStyle(color: Colors.white, fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: mainColor,
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                              ),
                              onPressed: () async {
                                try {
                                  await _tableService.createQr(table.tableId);
                                  _refreshTableList();
                                } catch (e) {
                                  _showErrorDialog("Lỗi khi tạo mã QR: ${e.toString()}");
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Thông tin bàn
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tên bàn: ${table.tableName}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: Colors.black87)),
                            const SizedBox(height: 6),
                            Text('Số ghế: ${table.numberOfSeats}',
                                style: const TextStyle(fontSize: 15, color: Colors.black87)),
                            const SizedBox(height: 6),
                            Text('Tình trạng: ${table.tableStatus}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: table.tableStatus == "Trống"
                                      ? Colors.green
                                      : Colors.redAccent,
                                )),
                            if (table.ownerTable != null && table.ownerTable!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text('Chủ bàn: ${table.ownerTable!}',
                                    style: const TextStyle(fontSize: 14, color: Colors.black54)),
                              ),
                            const SizedBox(height: 14),
                            // Nút Sửa / Xóa
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.edit,
                                        size: 18, color: Colors.white),
                                    label: const Text('Chỉnh sửa'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(30)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    onPressed: () =>
                                        _showUpdateTableDialog(table),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.delete,
                                        size: 18, color: Colors.white),
                                    label: const Text('Xóa'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(30)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    onPressed: () =>
                                        _showDeleteConfirmDialog(table),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
