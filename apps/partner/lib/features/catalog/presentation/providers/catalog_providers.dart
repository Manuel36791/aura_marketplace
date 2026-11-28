import 'package:core_di/core_di.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:partner/features/catalog/domain/entities/product.dart';
import 'package:partner/features/catalog/domain/usecases/create_product_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/get_products_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/toggle_availability_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/update_stock_usecase.dart';

enum CatalogFilter { all, lowStock, outOfStock, inactive }

class CatalogSummary {
  const CatalogSummary({
    required this.totalCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.inactiveCount,
  });
  final int totalCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int inactiveCount;
}

final getProductsUseCaseProvider = Provider<GetProductsUseCase>(
  (ref) => getIt<GetProductsUseCase>(),
);
final createProductUseCaseProvider = Provider<CreateProductUseCase>(
  (ref) => getIt<CreateProductUseCase>(),
);
final updateStockUseCaseProvider = Provider<UpdateStockUseCase>(
  (ref) => getIt<UpdateStockUseCase>(),
);
final toggleAvailabilityUseCaseProvider = Provider<ToggleAvailabilityUseCase>(
  (ref) => getIt<ToggleAvailabilityUseCase>(),
);

class CatalogSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String value) => state = value;
}

final catalogSearchQueryProvider =
    NotifierProvider<CatalogSearchQueryNotifier, String>(
      CatalogSearchQueryNotifier.new,
    );

class CatalogFilterNotifier extends Notifier<CatalogFilter> {
  @override
  CatalogFilter build() => CatalogFilter.all;
  void setFilter(CatalogFilter value) => state = value;
}

final catalogFilterProvider =
    NotifierProvider<CatalogFilterNotifier, CatalogFilter>(
      CatalogFilterNotifier.new,
    );

class CatalogNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    return ref.watch(getProductsUseCaseProvider)();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(getProductsUseCaseProvider)(),
    );
  }

  Future<Product> createProduct({
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stockQuantity,
    String? description,
  }) async {
    final current = state.value ?? const <Product>[];
    try {
      final created = await ref.read(createProductUseCaseProvider)(
        name: name,
        sku: sku,
        category: category,
        price: price,
        stockQuantity: stockQuantity,
        description: description,
      );
      state = AsyncValue.data([...current, created]);
      return created;
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }

  Future<void> updateStock({
    required String productId,
    required int stockQuantity,
  }) async {
    final current = state.value ?? const <Product>[];
    try {
      final updated = await ref.read(updateStockUseCaseProvider)(
        productId: productId,
        stockQuantity: stockQuantity,
      );
      state = AsyncValue.data(
        current.map((p) => p.id == productId ? updated : p).toList(),
      );
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }

  Future<void> toggleAvailability({
    required String productId,
    required bool isActive,
  }) async {
    final current = state.value ?? const <Product>[];
    try {
      final updated = await ref.read(toggleAvailabilityUseCaseProvider)(
        productId: productId,
        isActive: isActive,
      );
      state = AsyncValue.data(
        current.map((p) => p.id == productId ? updated : p).toList(),
      );
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }
}

final catalogNotifierProvider =
    AsyncNotifierProvider<CatalogNotifier, List<Product>>(CatalogNotifier.new);

final filteredCatalogProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final catalog = ref.watch(catalogNotifierProvider);
  final query = ref.watch(catalogSearchQueryProvider).toLowerCase();
  final filter = ref.watch(catalogFilterProvider);
  return catalog.whenData((products) {
    return products.where((p) {
      final matchesQuery =
          query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.sku.toLowerCase().contains(query);
      if (!matchesQuery) return false;
      switch (filter) {
        case CatalogFilter.all:
          return true;
        case CatalogFilter.lowStock:
          return p.isLowStock;
        case CatalogFilter.outOfStock:
          return p.isOutOfStock;
        case CatalogFilter.inactive:
          return !p.isActive;
      }
    }).toList();
  });
});

final catalogSummaryProvider = Provider<CatalogSummary>((ref) {
  final products =
      ref.watch(catalogNotifierProvider).value ?? const <Product>[];
  return CatalogSummary(
    totalCount: products.length,
    lowStockCount: products.where((p) => p.isLowStock).length,
    outOfStockCount: products.where((p) => p.isOutOfStock).length,
    inactiveCount: products.where((p) => !p.isActive).length,
  );
});
