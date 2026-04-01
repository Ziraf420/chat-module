import 'package:dio/dio.dart';
import '../models/product_model.dart';

class ShopApiService {
  // Sesuaikan IP dengan komputermu
  static const String baseUrl = 'http://192.168.89.175:8080/api';
  final String token;
  late final Dio _dio;

  ShopApiService({required this.token}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  // --- API PRODUK NORMAL ---
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get('/products');
      if (response.statusCode == 200 && response.data['status'] == true) {
        final List data = response.data['data'] ?? [];
        return data.map((e) => ProductModel.fromJson(e)).toList();
      }
      throw Exception('Gagal memuat produk dari server');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw Exception('Sesi expired (401)');
      throw Exception('Kesalahan jaringan: ${e.message}');
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    try {
      final response = await _dio.post(
        '/products',
        data: {
          'name': product.name,
          'description': product.description,
          'price': product.price,
          'stock': product.stock,
          'image_url': product.imageUrl,
        },
      );
      return response.statusCode == 201;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw Exception('Sesi expired (401)');
      return false;
    }
  }

  // --- API SPECIAL OFFER (FITUR BARU) ---
  Future<String?> createSpecialOffer({
    required String productId,
    required String targetBuyerId,
    required double specialPrice,
    required int qty,
  }) async {
    try {
      final response = await _dio.post(
        '/special-offers',
        data: {
          'product_id': productId,
          'target_buyer_id': targetBuyerId,
          'special_price': specialPrice,
          'qty': qty,
        },
      );
      if (response.statusCode == 201) {
        return response.data['data']['id']; // Return Offer ID
      }
      return null;
    } catch (e) {
      // BANTUAN TESTING: Kalau server Golang mati, kita kasih ID bohongan biar UI chat jalan
      print("Warning: Server error/mati. Pake mock data buat testing UI.");
      return "OFF-TEST-${DateTime.now().millisecondsSinceEpoch}";
    }
  }

  Future<Map<String, dynamic>> getSpecialOffer(String offerId) async {
    try {
      final response = await _dio.get('/special-offers/$offerId');
      if (response.statusCode == 200 && response.data['status'] == true) {
        return response.data['data'];
      }
      throw Exception('Gagal memuat penawaran');
    } catch (e) {
      // BANTUAN TESTING: Kalau server Golang mati, balikin data bohongan ke halaman checkout
      return {"product_id": "PRD-999", "special_price": 45000.0, "qty": 10};
    }
  }
}
