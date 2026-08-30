import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/catalog_repository.dart';

enum SearchPhase { idle, searching, results, empty }

class SearchPageController extends GetxController {
  SearchPageController(this._catalog);

  final CatalogRepository _catalog;
  final _box = GetStorage();
  static const _recentKey = 'recent_searches';

  final textCtrl = TextEditingController();
  final Rx<SearchPhase> phase = SearchPhase.idle.obs;
  final RxString query = ''.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<String> recent = <String>[].obs;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    recent.assignAll(
      (_box.read<List<dynamic>>(_recentKey) ?? []).map((e) => e.toString()),
    );
  }

  @override
  void onClose() {
    _debounce?.cancel();
    textCtrl.dispose();
    super.onClose();
  }

  void onChanged(String value) {
    query.value = value;
    _debounce?.cancel();
    if (value.trim().length < 2) {
      phase.value = SearchPhase.idle;
      return;
    }
    phase.value = SearchPhase.searching;
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () => _run(value.trim()),
    );
  }

  Future<void> _run(String q) async {
    try {
      final res = await _catalog.search(q);
      products.assignAll(res.products);
      categories.assignAll(res.categories);
      phase.value = res.isEmpty ? SearchPhase.empty : SearchPhase.results;
    } catch (_) {
      phase.value = SearchPhase.empty;
    }
  }

  void submit(String value) {
    final q = value.trim();
    if (q.isEmpty) return;
    _saveRecent(q);
    _run(q);
  }

  void useRecent(String value) {
    textCtrl.text = value;
    query.value = value;
    submit(value);
  }

  void clear() {
    textCtrl.clear();
    query.value = '';
    phase.value = SearchPhase.idle;
    products.clear();
    categories.clear();
  }

  void clearRecent() {
    recent.clear();
    _box.remove(_recentKey);
  }

  void _saveRecent(String q) {
    final list = [q, ...recent.where((e) => e.toLowerCase() != q.toLowerCase())];
    recent.assignAll(list.take(6).toList());
    _box.write(_recentKey, recent.toList());
  }

  void openProduct(ProductModel p) => Get.toNamed(
        AppRoutes.productDetails,
        arguments: {'product': p, 'heroTag': 'search_${p.id}'},
      );

  void openCategory(CategoryModel c) => Get.toNamed(
        AppRoutes.productList,
        arguments: {'categoryId': c.id, 'title': c.name},
      );

  void openAskTheekart() => Get.toNamed(AppRoutes.askTheekart);
}
