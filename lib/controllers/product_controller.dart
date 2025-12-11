import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class ProductController extends GetxController {
  // Servis
  final FirestoreService _firestoreService = FirestoreService();

  // --- STATE (OBSERVABLES) ---
  // Tüm ürünler listesi (RxList)
  var products = <Product>[].obs;

  // Arama metni
  var searchQuery = ''.obs;

  // Seçili kategori (Null ise tümü)
  var selectedCategory = Rxn<ProductCategory>();

  // Yükleniyor durumu (İşlem yaparken butonları kilitlemek için)
  var isLoading = false.obs;

  // --- INIT ---
  @override
  void onInit() {
    super.onInit();
    // Controller başlar başlamaz ürünleri dinlemeye başla (Bind Stream)
    // FirestoreService'deki getProducts stream'ini 'products' listesine bağlar.
    products.bindStream(_firestoreService.getProducts());
  }

  // --- GETTERS (COMPUTED PROPS) ---
  // UI'da göstereceğimiz filtrelenmiş liste
  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesSearch = product.name.toLowerCase().contains(searchQuery.value.toLowerCase());
      final matchesCategory = selectedCategory.value == null || product.category == selectedCategory.value;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // --- ACTIONS (CRUD) ---

  // Ürün Ekle
  Future<void> addProduct(Product product) async {
    isLoading.value = true;
    try {
      await _firestoreService.addProduct(product);
      Get.back(); // Sayfayı kapat
      Get.snackbar("Başarılı", "Ürün başarıyla eklendi",
          backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Hata", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // Ürün Güncelle
  Future<void> updateProduct(String id, Product product) async {
    isLoading.value = true;
    try {
      await _firestoreService.updateProduct(id, product);
      Get.back(); // Dialogu kapat
      Get.snackbar("Güncellendi", "Ürün bilgileri güncellendi",
          backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Hata", e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // Ürün Sil
  Future<void> deleteProduct(String id) async {
    try {
      await _firestoreService.deleteProduct(id);
      // GetX ile Snackbar göstermek çok kolay
      Get.snackbar("Silindi", "Ürün başarıyla silindi",
          backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Hata", e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // Arama metnini güncelle
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  // Kategori değiştir
  void updateCategory(ProductCategory? category) {
    selectedCategory.value = category;
  }
}