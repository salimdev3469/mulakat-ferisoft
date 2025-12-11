import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart'; // GetX kütüphanesi
import '../models/product.dart';
import '../controllers/product_controller.dart'; // Controller import edildi

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Servis yerine Controller'ı buluyoruz
  final ProductController productController = Get.find();

  // Form Kontrolcüleri
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _imageController = TextEditingController(); // Yeni: Görsel Linki

  // Varsayılan Kategori
  ProductCategory _selectedCategory = ProductCategory.elektronik;

  // Renk Paleti
  final Color _primaryBlue = const Color(0xFF5CA4EA);
  final Color _bgLightBlue = const Color(0xFFF0F6FF);
  final Color _inputBorderColor = Colors.grey.shade300;

  @override
  void initState() {
    super.initState();
    // Görsel linki değiştiğinde önizlemeyi güncellemek için listener ekliyoruz
    _imageController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    // 1. Validasyon
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 2. Ürün Nesnesi Oluşturma
    final newProduct = Product(
      id: '',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      price: double.parse(_priceController.text),
      stock: int.parse(_stockController.text),
      category: _selectedCategory,
      // Görsel linki boşsa null gönder, doluysa trimleyip gönder
      imageUrl: _imageController.text.trim().isEmpty ? null : _imageController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // 3. Controller üzerinden kayıt
    await productController.addProduct(newProduct);
  }

  // Input Alanları için Özel Tasarım Yardımcısı
  InputDecoration _buildInputDecoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      prefixIcon: icon != null ? Icon(icon, color: Colors.grey.shade400) : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _inputBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  // Etiket Yardımcısı
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLightBlue,
      body: Column(
        children: [
          // --- ÖZEL HEADER ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 25, left: 20, right: 20),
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
            child: Row(
              children: [
                InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                const Expanded(
                  child: Text(
                    "Yeni Ürün Ekle",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 40), // Başlığı ortalamak için dummy boşluk
              ],
            ),
          ),

          // --- FORM ALANI ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // --- GÖRSEL ÖNİZLEME ALANI (LIVE PREVIEW) ---
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _inputBorderColor),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: _imageController.text.trim().isNotEmpty
                          ? Image.network(
                        _imageController.text.trim(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image, size: 40, color: Colors.red),
                                const SizedBox(height: 8),
                                Text("Görsel Yüklenemedi", style: TextStyle(color: Colors.grey.shade600)),
                              ],
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(child: CircularProgressIndicator(color: _primaryBlue));
                        },
                      )
                          : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, size: 50, color: _primaryBlue.withOpacity(0.5)),
                            const SizedBox(height: 8),
                            Text("Görsel Önizleme", style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- BEYAZ KART FORM ---
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // --- Görsel URL Input ---
                          _buildLabel('Görsel Bağlantısı (URL)'),
                          TextFormField(
                            controller: _imageController,
                            decoration: _buildInputDecoration('https://ornek.com/resim.png', icon: Icons.link),
                            keyboardType: TextInputType.url,
                          ),

                          // --- Ürün Adı ---
                          _buildLabel('Ürün Adı'),
                          TextFormField(
                            controller: _nameController,
                            decoration: _buildInputDecoration('Örn: Kablosuz Kulaklık', icon: Icons.shopping_bag_outlined),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Ürün adı boş olamaz';
                              if (value.trim().length < 3) return 'En az 3 karakter girmelisiniz';
                              return null;
                            },
                          ),

                          // --- Açıklama ---
                          _buildLabel('Açıklama'),
                          TextFormField(
                            controller: _descController,
                            maxLines: 3,
                            decoration: _buildInputDecoration('Ürün özelliklerini giriniz...', icon: Icons.description_outlined),
                            validator: (value) => value == null || value.trim().isEmpty ? 'Açıklama boş olamaz' : null,
                          ),

                          // --- Fiyat ve Stok (Yan Yana) ---
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Fiyat (₺)'),
                                    TextFormField(
                                      controller: _priceController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                                      decoration: _buildInputDecoration('0.00', icon: Icons.attach_money),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) return 'Zorunlu';
                                        if (double.tryParse(value) == null) return 'Geçersiz';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Stok Adedi'),
                                    TextFormField(
                                      controller: _stockController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                      decoration: _buildInputDecoration('0', icon: Icons.inventory_2_outlined),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) return 'Zorunlu';
                                        if (int.tryParse(value) == null) return 'Geçersiz';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // --- Kategori Seçimi ---
                          _buildLabel('Kategori'),
                          DropdownButtonFormField<ProductCategory>(
                            value: _selectedCategory,
                            decoration: _buildInputDecoration('Seçiniz', icon: Icons.category_outlined),
                            icon: const Icon(Icons.arrow_drop_down),
                            dropdownColor: Colors.white,
                            items: ProductCategory.values.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(category.toName),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _selectedCategory = value);
                            },
                          ),
                          const SizedBox(height: 30),

                          // --- BUTONLAR ---
                          Row(
                            children: [
                              // İptal Butonu
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Get.back(),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    side: BorderSide(color: Colors.red.shade200),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text('İptal', style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Kaydet Butonu
                              Expanded(
                                child: Obx(() => ElevatedButton(
                                  onPressed: productController.isLoading.value ? null : _saveProduct,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryBlue,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 4,
                                    shadowColor: _primaryBlue.withOpacity(0.4),
                                  ),
                                  child: productController.isLoading.value
                                      ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                  )
                                      : const Text(
                                    'Kaydet',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                                  ),
                                )),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}