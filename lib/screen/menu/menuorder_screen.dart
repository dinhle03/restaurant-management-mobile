import 'package:flutter/material.dart';
import '../../config/config_url.dart';
import '../../models/menu_order.dart';
import '../../services/menu_order_service.dart';

class MenuOrderScreen extends StatefulWidget {
  const MenuOrderScreen({super.key});

  @override
  State<MenuOrderScreen> createState() => _MenuOrderScreenState();
}

class _MenuOrderScreenState extends State<MenuOrderScreen> {
  final MenuService _menuService = MenuService();
  late Future<List<MenuOrderModel>> _menusFuture;

  final Map<int, int> _selectedVariantIndex = {};
  final Map<int, int> _quantity = {};

  @override
  void initState() {
    super.initState();
    _menusFuture = _menuService.getAvailableMenus();
  }

  Future<void> _refreshMenus() async {
    setState(() {
      _menusFuture = _menuService.getAvailableMenus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu Order"),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: FutureBuilder<List<MenuOrderModel>>(
        future: _menusFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }

          final menus = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refreshMenus,
            color: Colors.orange,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: menus.length,
              itemBuilder: (context, index) {
                final menu = menus[index];
                int selectedIndex = _selectedVariantIndex[menu.menuId] ?? 0;
                if (selectedIndex >= menu.variants.length) {
                  selectedIndex = 0;
                  _selectedVariantIndex[menu.menuId] = 0;
                }
                final selectedVariant = menu.variants[selectedIndex];
                final quantity = _quantity[menu.menuId] ?? 0;

                final imageUrl = menu.images.isNotEmpty
                    ? (menu.images.first.startsWith("http")
                    ? menu.images.first
                    : "${Config_URL.baseUrl}/${menu.images.first}")
                    : "${Config_URL.baseUrl}/Image/Default/noimage.png";

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: const Color(0xFFFFF8F2),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ảnh món ăn (to hơn, dài hơn)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            imageUrl,
                            width: 100, // to hơn
                            height: 170, // dài hơn để cân khung
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 100,
                              height: 130,
                              color: Colors.grey[300],
                              child: const Icon(Icons.fastfood, size: 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Cột thông tin bên phải
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tên món
                              Text(
                                menu.menuName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),

                              // Giá (nằm dưới tên món)
                              Text(
                                "${selectedVariant.price.toStringAsFixed(0)}₫",
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              // Các biến thể size (S, M, L)
                              Wrap(
                                spacing: 6,
                                children: List.generate(menu.variants.length,
                                        (vIndex) {
                                      final variant = menu.variants[vIndex];
                                      final isSelected = vIndex == selectedIndex;

                                      return ChoiceChip(
                                        label: Text(
                                          variant.foodSizeName,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.black,
                                            fontSize: 13,
                                          ),
                                        ),
                                        selected: isSelected,
                                        selectedColor: Colors.orange,
                                        onSelected: (_) {
                                          setState(() {
                                            _selectedVariantIndex[menu.menuId] =
                                                vIndex;
                                          });
                                        },
                                      );
                                    }),
                              ),

                              // Nút tăng giảm số lượng
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if ((_quantity[menu.menuId] ?? 0) > 0) {
                                          _quantity[menu.menuId] =
                                          (_quantity[menu.menuId]! - 1);
                                        }
                                      });
                                    },
                                  ),
                                  Text(
                                    "${_quantity[menu.menuId] ?? 0}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _quantity[menu.menuId] =
                                            (_quantity[menu.menuId] ?? 0) + 1;
                                      });
                                    },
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
            ),
          );
        },
      ),
    );
  }
}
