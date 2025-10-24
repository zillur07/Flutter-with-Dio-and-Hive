// import 'package:get/get.dart';
// import '../models/product_model.dart';
// import '../services/api_service.dart';

// class ProductController extends GetxController {
//   final ApiService _apiService = ApiService();

//   var products = <Product>[].obs;
//   var isLoading = false.obs;
//   var errorMessage = ''.obs;

//   @override
//   void onInit() {
//     fetchProducts();
//     super.onInit();
//   }

//   Future<void> fetchProducts() async {
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';
//       final data = await _apiService.fetchProducts();
//       products.assignAll(data);
//     } catch (e) {
//       errorMessage.value = e.toString();
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../models/product_model.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var isLoading = true.obs;
  final Dio dio = Dio();
  final Box<Product> box = Hive.box<Product>('productsBox');

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    // প্রথমে Hive থেকে ডেটা লোড করো
    final cachedData = box.values.toList();
    if (cachedData.isNotEmpty) {
      products.value = cachedData;
      isLoading.value = false;
    }

    // তারপর API থেকে নতুন ডেটা নাও
    try {
      final response = await dio.get('https://dummyjson.com/products');
      if (response.statusCode == 200) {
        final data = response.data['products'] as List;
        final fetchedProducts = data.map((e) => Product.fromJson(e)).toList();

        products.value = fetchedProducts;

        // Hive এ সেভ করো
        await box.clear();
        await box.addAll(fetchedProducts);
      }
    } catch (e) {
      print('Error fetching products: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
