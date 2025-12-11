import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart'; // GetX navigasyon ve snackbar için

import '../models/product.dart';
import '../services/firestore_service.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirestoreService _firestoreService = FirestoreService();
    final dateFormat = DateFormat('dd MMM yyyy');

    // --- RENK PALETİ ---
    final Color _primaryBlue = const Color(0xFF5CA4EA);
    final Color _bgLightBlue = const Color(0xFFF0F6FF);
    final Color _textDark = const Color(0xFF1F2937);
    final Color _chipBlueBg = const Color(0xFFE0F2FE);
    final Color _chipBlueText = const Color(0xFF0284C7);
    final Color _chipRedBg = const Color(0xFFFEE2E2);
    final Color _chipRedText = const Color(0xFFDC2626);

    // Placeholder Görsel
    const String _noImageUrl = "https://placehold.co/600x400/png?text=No+Image";

    return Scaffold(
      backgroundColor: _bgLightBlue,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('products').doc(product.id).snapshots(),
        builder: (context, snapshot) {
          Product currentProduct = product;

          if (snapshot.hasData && snapshot.data!.exists) {
            currentProduct = Product.fromFirestore(snapshot.data as DocumentSnapshot<Map<String, dynamic>>);
          }

          // Görsel Link Kontrolü
          String displayImage = (currentProduct.imageUrl != null && currentProduct.imageUrl!.isNotEmpty)
              ? currentProduct.imageUrl!
              : _noImageUrl;

          return Column(
            children: [
              // 1. HEADER ALANI (Mavi)
              Container(
                padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
                decoration: BoxDecoration(
                  color: _primaryBlue,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(color: _primaryBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Geri Butonu
                    InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      ),
                    ),
                    const Text(
                      "Ürün Detayı",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    // Aksiyon Butonları (Edit / Delete)
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _showEditDialog(context, currentProduct),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                            child: const Icon(Icons.edit, color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => _confirmDelete(context, _firestoreService),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                            child: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              // 2. İÇERİK (Scrollable)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- ÜRÜN GÖRSELİ ---
                      Hero(
                        tag: currentProduct.id, // Liste sayfasındaki Hero tag ile eşleşmeli
                        child: Container(
                          height: 250,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5)),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.network(
                              displayImage,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Image.network(_noImageUrl, fit: BoxFit.cover),
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(child: CircularProgressIndicator(color: _primaryBlue));
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // --- ÜRÜN BİLGİ KARTI ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kategori ve Stok Chips
                            Row(
                              children: [
                                _buildCustomChip(
                                  text: currentProduct.category.toName,
                                  bgColor: _chipBlueBg,
                                  textColor: _chipBlueText,
                                ),
                                const SizedBox(width: 10),
                                _buildCustomChip(
                                  text: 'Stok: ${currentProduct.stock}',
                                  bgColor: currentProduct.stock > 0 ? Colors.grey.shade100 : _chipRedBg,
                                  textColor: currentProduct.stock > 0 ? _textDark : _chipRedText,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Ürün Adı
                            Text(
                              currentProduct.name,
                              style: TextStyle(
                                color: _textDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Fiyat (Mavi Renk)
                            Text(
                              '₺${currentProduct.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: _primaryBlue, // Mavi Renk
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 30),

                            // Açıklama Başlığı
                            const Text(
                              "Ürün Açıklaması",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),

                            // Açıklama Metni
                            Text(
                              currentProduct.description,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: _textDark.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // --- TARİH BİLGİSİ ---
                      Center(
                        child: Text(
                          'Eklenme Tarihi: ${dateFormat.format(currentProduct.createdAt)}',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCustomChip({required String text, required Color bgColor, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _confirmDelete(BuildContext context, FirestoreService service) {
    Get.defaultDialog(
      title: "Ürünü Sil",
      middleText: "Bu ürünü silmek istediğinize emin misiniz?",
      textConfirm: "Sil",
      textCancel: "İptal",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back(); // Dialogu kapat
        await service.deleteProduct(product.id);
        Get.back(); // Detay sayfasını kapat
        Get.snackbar("Silindi", "Ürün başarıyla silindi", backgroundColor: Colors.orange, colorText: Colors.white);
      },
    );
  }

  void _showEditDialog(BuildContext context, Product currentProduct) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EditProductDialog(product: currentProduct),
    );
  }
}

// --- EDIT DIALOG (Görsel Alanı Eklendi) ---
class _EditProductDialog extends StatefulWidget {
  final Product product;
  const _EditProductDialog({required this.product});

  @override
  State<_EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<_EditProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _service = FirestoreService();

  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _imageCtrl; // Yeni
  late ProductCategory _selectedCategory;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.product.name);
    _descCtrl = TextEditingController(text: widget.product.description);
    _priceCtrl = TextEditingController(text: widget.product.price.toString());
    _stockCtrl = TextEditingController(text: widget.product.stock.toString());
    _imageCtrl = TextEditingController(text: widget.product.imageUrl ?? ""); // Yeni
    _selectedCategory = widget.product.category;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose(); _stockCtrl.dispose(); _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final updatedProduct = widget.product.copyWith(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
        stock: int.parse(_stockCtrl.text),
        category: _selectedCategory,
        imageUrl: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
      );
      await _service.updateProduct(widget.product.id, updatedProduct);
      if (mounted) {
        Navigator.pop(context);
        Get.snackbar("Güncellendi", "Ürün bilgileri güncellendi", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      if (mounted) Get.snackbar("Hata", e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Görsel URL Alanı
                TextFormField(
                  controller: _imageCtrl,
                  decoration: const InputDecoration(labelText: 'Görsel URL', prefixIcon: Icon(Icons.image)),
                ),
                const SizedBox(height: 10),

                TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Ürün Adı'), validator: (v) => v!.isEmpty ? 'Boş olamaz' : null),
                TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Açıklama'), maxLines: 2),

                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Fiyat'), keyboardType: TextInputType.number)),
                    const SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stok'), keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<ProductCategory>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: ProductCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.toName))).toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v!),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
            onPressed: _isLoading ? null : _updateProduct,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5CA4EA)),
            child: const Text('Güncelle', style: TextStyle(color: Colors.white))),
      ],
    );
  }
}