import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../models/product.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatelessWidget {
  ProductsScreen({Key? key}) : super(key: key);

  final ProductController controller = Get.put(ProductController());

  // --- RENK PALETİ ---
  final Color _primaryBlue = const Color(0xFF5CA4EA);
  final Color _bgLightBlue = const Color(0xFFF9FAFB); // Daha clean bir gri-beyaz tonu
  final Color _textDark = const Color(0xFF1F2937);

  // --- GÖRSELİ OLMAYAN ÜRÜNLER İÇİN PLACEHOLDER ---
  // Buraya kendi "Resim Yok" görsel linkini yapıştırabilirsin.
  final String _noImageUrl = "https://placehold.co/400x400/png?text=No+Image";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLightBlue,
      body: Column(
        children: [
          // 1. HEADER
          _buildHeaderArea(),

          // 2. GRID LİSTE (E-Ticaret Tarzı)
          Expanded(
            child: Obx(() {
              if (controller.products.isEmpty) {
                return const Center(child: Text('Henüz ürün yok veya yükleniyor...', style: TextStyle(color: Colors.grey)));
              }

              final filteredList = controller.filteredProducts;

              if (filteredList.isEmpty) {
                return const Center(child: Text('Aradığınız kriterlere uygun ürün bulunamadı.'));
              }

              // ListView yerine GridView kullanıyoruz
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 80), // Alttan FAB için boşluk
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Yan yana 2 ürün
                  childAspectRatio: 0.70, // Kartın boy/en oranı (Dikey dikdörtgen)
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  return _buildEcommerceCard(context, filteredList[index]);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryBlue,
        elevation: 4,
        onPressed: () {
          Get.to(() => const AddProductScreen());
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _buildHeaderArea() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 25, left: 20, right: 20),
      decoration: BoxDecoration(
        color: _primaryBlue,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: _primaryBlue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Mağaza Ürünleri", // Başlığı biraz daha ticari yaptık
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (val) => controller.updateSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Ürün ara...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: Obx(() => DropdownButton<ProductCategory?>(
                    value: controller.selectedCategory.value,
                    hint: const Icon(Icons.filter_list, color: Colors.blue),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      const DropdownMenuItem<ProductCategory?>(
                        value: null,
                        child: Text("Tümü", style: TextStyle(color: Colors.black87)),
                      ),
                      ...ProductCategory.values.map((category) {
                        return DropdownMenuItem<ProductCategory?>(
                          value: category,
                          child: Text(category.toName),
                        );
                      }).toList(),
                    ],
                    onChanged: (ProductCategory? newValue) {
                      controller.updateCategory(newValue);
                    },
                  )),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- YENİ E-TİCARET KART TASARIMI ---
  Widget _buildEcommerceCard(BuildContext context, Product product) {
    bool isOutOfStock = product.stock == 0;

    // Üründe resim yoksa veya boşsa placeholder kullan
    String displayImage = (product.imageUrl != null && product.imageUrl!.isNotEmpty)
        ? product.imageUrl!
        : _noImageUrl;

    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetailScreen(product: product));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Ürün Görseli (Expanded ile kalan alanı doldurur)
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        displayImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Link kırık ise placeholder göster
                          return Image.network(_noImageUrl, fit: BoxFit.cover);
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(child: CircularProgressIndicator(color: _primaryBlue, strokeWidth: 2));
                        },
                      ),
                    ),
                  ),
                  // Stok Rozeti (Görselin üzerinde)
                  if (isOutOfStock)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "Tükendi",
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 2. Ürün Bilgileri (Alt Kısım)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori (Küçük gri yazı)
                  Text(
                    product.category.toName.toUpperCase(),
                    style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),

                  // Ürün Adı
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark),
                  ),
                  const SizedBox(height: 8),

                  // Fiyat ve Aksiyonlar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₺${product.price.toStringAsFixed(0)}', // Kuruşsuz daha temiz görünüm
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _primaryBlue),
                      ),

                      // Edit ve Delete Butonları (Mini)
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _showEditDialog(context, product),
                            child: Icon(Icons.edit, size: 18, color: Colors.grey[400]),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _confirmDelete(product.id),
                            child: Icon(Icons.delete_outline, size: 18, color: Colors.red[300]),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String productId) {
    Get.defaultDialog(
        title: "Ürünü Sil",
        middleText: "Bu ürünü silmek istediğinize emin misiniz?",
        textConfirm: "Sil",
        textCancel: "İptal",
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () {
          Get.back();
          controller.deleteProduct(productId);
        }
    );
  }

  void _showEditDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _EditProductDialog(product: product),
    );
  }
}

// --- GÜNCELLENMİŞ EDIT DIALOG (Görsel URL Alanı Eklendi) ---
class _EditProductDialog extends StatefulWidget {
  final Product product;
  const _EditProductDialog({required this.product});
  @override
  State<_EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<_EditProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final ProductController controller = Get.find();

  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _imageCtrl; // Yeni
  late ProductCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.product.name);
    _descCtrl = TextEditingController(text: widget.product.description);
    _priceCtrl = TextEditingController(text: widget.product.price.toString());
    _stockCtrl = TextEditingController(text: widget.product.stock.toString());
    // Eğer görsel null ise boş string ata
    _imageCtrl = TextEditingController(text: widget.product.imageUrl ?? "");
    _selectedCategory = widget.product.category;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose(); _stockCtrl.dispose(); _imageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Görsel URL Alanı
          TextFormField(
            controller: _imageCtrl,
            decoration: const InputDecoration(
              labelText: 'Görsel URL',
              hintText: 'https://...',
              prefixIcon: Icon(Icons.image),
            ),
          ),
          const SizedBox(height: 10),

          TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Ürün Adı'), validator: (v)=>v!.isEmpty?'Zorunlu':null),
          TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Açıklama')),

          Row(
            children: [
              Expanded(child: TextFormField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fiyat'))),
              const SizedBox(width: 10),
              Expanded(child: TextFormField(controller: _stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok'))),
            ],
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<ProductCategory>(
            value: _selectedCategory,
            items: ProductCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.toName))).toList(),
            onChanged: (v) => setState(() => _selectedCategory = v!),
          ),
        ])),
      ),
      actions: [
        TextButton(onPressed: ()=>Get.back(), child: const Text('İptal')),
        Obx(() => ElevatedButton(
            onPressed: controller.isLoading.value ? null : () {
              if (_formKey.currentState!.validate()) {
                final updated = widget.product.copyWith(
                  name: _nameCtrl.text,
                  category: _selectedCategory,
                  price: double.parse(_priceCtrl.text),
                  stock: int.parse(_stockCtrl.text),
                  // Görseli güncelle (boşsa null gönder)
                  imageUrl: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
                );
                controller.updateProduct(widget.product.id, updated);
              }
            },
            child: controller.isLoading.value
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                : const Text('Güncelle')
        )),
      ],
    );
  }
}