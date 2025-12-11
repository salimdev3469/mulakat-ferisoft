import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart'; // Product modelinin olduğu yolu buraya ekle

class FirestoreService {
  // Singleton pattern (İsteğe bağlı): Servisin tek bir örneği üzerinden çalışmasını sağlar.
  // Bu kısmı kullanmak istemezsen direkt metodları çağırabilirsin.
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  // Koleksiyon referansını tek bir yerden yönetmek
  final CollectionReference _productsCollection =
  FirebaseFirestore.instance.collection('products');

  /// 1. TÜM ÜRÜNLERİ GETİR (Stream)
  /// StreamBuilder ile kullanılarak veritabanındaki değişiklikleri anlık yansıtır.
  Stream<List<Product>> getProducts() {
    return _productsCollection
        .orderBy('createdAt', descending: true) // En yeni eklenen en üstte
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        // Modeldeki fromFirestore metodunu kullanarak dönüşüm yapıyoruz
        return Product.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
      }).toList();
    });
  }

  /// 2. TEK ÜRÜN GETİR (Future)
  /// Detay sayfasına giderken veya tekil işlem yaparken kullanılır.
  Future<Product?> getProduct(String id) async {
    try {
      final doc = await _productsCollection.doc(id).get();
      if (doc.exists) {
        return Product.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
      }
      return null;
    } catch (e) {
      print("Ürün getirme hatası: $e");
      rethrow;
    }
  }

  /// 3. YENİ ÜRÜN EKLE (Future)
  /// ID Firestore tarafından otomatik oluşturulur.
  Future<void> addProduct(Product product) async {
    try {
      // Modeldeki toFirestore metodunu kullanarak Map'e çeviriyoruz.
      // Not: Modeldeki 'id' alanı add işleminde kullanılmaz, Firestore kendi ID'sini atar.
      await _productsCollection.add(product.toFirestore());
    } catch (e) {
      print("Ürün ekleme hatası: $e");
      rethrow;
    }
  }

  /// 4. ÜRÜN GÜNCELLE (Future)
  /// Var olan bir dökümanı ID'sine göre günceller.
  Future<void> updateProduct(String id, Product product) async {
    try {
      // Güncelleme yaparken updatedAt alanını şu anki zamana güncelliyoruz
      // Eğer product nesnesi zaten güncel geldiyse direkt product.toFirestore() yeterli.
      // Ancak garanti olsun diye burada tekrar set edebiliriz.
      Map<String, dynamic> data = product.toFirestore();
      data['updatedAt'] = Timestamp.now(); // Server tarafında da timestamp kullanılabilir

      await _productsCollection.doc(id).update(data);
    } catch (e) {
      print("Ürün güncelleme hatası: $e");
      rethrow;
    }
  }

  /// 5. ÜRÜN SİL (Future)
  Future<void> deleteProduct(String id) async {
    try {
      await _productsCollection.doc(id).delete();
    } catch (e) {
      print("Ürün silme hatası: $e");
      rethrow;
    }
  }
}