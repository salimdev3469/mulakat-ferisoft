import 'package:cloud_firestore/cloud_firestore.dart';

/// Kategorileri tip güvenliği (Type Safety) için Enum olarak yönetiyoruz.
enum ProductCategory {
  elektronik,
  bilgisayar,
  tablet,
  aksesuar,
  oyun,
  diger; // Bilinmeyen bir kategori gelirse fallback

  // Enum -> String (Firestore'a kaydederken)
  String get toName {
    switch (this) {
      case ProductCategory.elektronik: return 'Elektronik';
      case ProductCategory.bilgisayar: return 'Bilgisayar';
      case ProductCategory.tablet: return 'Tablet';
      case ProductCategory.aksesuar: return 'Aksesuar';
      case ProductCategory.oyun: return 'Oyun';
      default: return 'Diğer';
    }
  }

  // String -> Enum (Firestore'dan çekerken)
  static ProductCategory fromName(String? name) {
    switch (name) {
      case 'Elektronik': return ProductCategory.elektronik;
      case 'Bilgisayar': return ProductCategory.bilgisayar;
      case 'Tablet': return ProductCategory.tablet;
      case 'Aksesuar': return ProductCategory.aksesuar;
      case 'Oyun': return ProductCategory.oyun;
      default: return ProductCategory.diger;
    }
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final ProductCategory category;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 1. Firestore DocumentSnapshot -> Product Modeli
  /// Veri tabanından gelen veriyi uygulama içinde kullanacağımız nesneye çevirir.
  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    // Veri yoksa veya hata oluşursa güvenli varsayılan değerler
    if (data == null) {
      throw StateError('Doküman verisi boş olamaz: ${doc.id}');
    }

    return Product(
      id: doc.id, // Doküman ID'sini modelin içine alıyoruz
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      // Firestore sayıları bazen int bazen double saklayabilir, 'num' ile dönüştürmek güvenlidir.
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: (data['stock'] as int?) ?? 0,
      category: ProductCategory.fromName(data['category']),
      imageUrl: data['imageUrl'], // Nullable olduğu için direkt atayabiliriz
      // Timestamp -> DateTime dönüşümü
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// 2. Product Modeli -> Firestore Map
  /// Uygulamadaki nesneyi veri tabanına kaydetmek için Map'e çevirir.
  Map<String, dynamic> toFirestore() {
    return {
      // 'id' alanını genellikle map içine koymayız çünkü dokümanın kendi key'idir,
      // ama sorgularda kolaylık olsun istersen buraya 'id': id ekleyebilirsin.
      // Standart kullanımda hariç tutulur:
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category.toName, // Enum string'e çevriliyor
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt), // DateTime -> Timestamp
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// 3. copyWith Metodu
  /// Mevcut bir nesnenin sadece belirli alanlarını değiştirip yeni bir kopyasını oluşturur.
  /// (Örn: Ürün güncelleme ekranında sadece fiyatı değiştirmek istediğinde)
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    ProductCategory? category,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}