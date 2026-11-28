import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:partner/features/catalog/domain/entities/product.dart';
import 'package:partner/features/catalog/domain/failures/catalog_failure.dart';
import 'package:partner/features/catalog/domain/usecases/create_product_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/get_products_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/toggle_availability_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/update_stock_usecase.dart';
import 'package:partner/features/catalog/presentation/providers/catalog_providers.dart';

class MockGetProducts extends Mock implements GetProductsUseCase {}

class MockCreateProduct extends Mock implements CreateProductUseCase {}

class MockUpdateStock extends Mock implements UpdateStockUseCase {}

class MockToggleAvailability extends Mock
    implements ToggleAvailabilityUseCase {}

void main() {
  late MockGetProducts getProducts;
  late MockCreateProduct createProduct;
  late MockUpdateStock updateStock;
  late MockToggleAvailability toggleAvailability;

  setUp(() {
    getProducts = MockGetProducts();
    createProduct = MockCreateProduct();
    updateStock = MockUpdateStock();
    toggleAvailability = MockToggleAvailability();
  });

  Product p(String id, {int stock = 10, bool active = true}) => Product(
    id: id,
    name: 'P$id',
    sku: 'SKU$id',
    category: 'c',
    price: 1.0,
    stockQuantity: stock,
    isActive: active,
  );

  ProviderContainer make() => ProviderContainer(
    overrides: [
      getProductsUseCaseProvider.overrideWithValue(getProducts),
      createProductUseCaseProvider.overrideWithValue(createProduct),
      updateStockUseCaseProvider.overrideWithValue(updateStock),
      toggleAvailabilityUseCaseProvider.overrideWithValue(toggleAvailability),
    ],
  );

  test('load products', () async {
    when(() => getProducts()).thenAnswer((_) async => [p('1')]);
    final c = make();
    addTearDown(c.dispose);
    final result = await c.read(catalogNotifierProvider.future);
    expect(result.length, 1);
  });

  test('filter/search/summary', () async {
    when(() => getProducts()).thenAnswer(
      (_) async => [p('1', stock: 2), p('2', stock: 0, active: false)],
    );
    final c = make();
    addTearDown(c.dispose);
    await c.read(catalogNotifierProvider.future);
    c.read(catalogSearchQueryProvider.notifier).setQuery('p1');
    c.read(catalogFilterProvider.notifier).setFilter(CatalogFilter.lowStock);
    final filtered = c.read(filteredCatalogProvider).value!;
    expect(filtered.length, 1);
    final summary = c.read(catalogSummaryProvider);
    expect(summary.totalCount, 2);
  });

  test('createProduct appends', () async {
    when(() => getProducts()).thenAnswer((_) async => [p('1')]);
    final created = p('2');
    when(
      () => createProduct(
        name: any(named: 'name'),
        sku: any(named: 'sku'),
        category: any(named: 'category'),
        price: any(named: 'price'),
        stockQuantity: any(named: 'stockQuantity'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) async => created);
    final c = make();
    addTearDown(c.dispose);
    await c.read(catalogNotifierProvider.future);
    final res = await c
        .read(catalogNotifierProvider.notifier)
        .createProduct(
          name: 'n',
          sku: 's',
          category: 'c',
          price: 1,
          stockQuantity: 5,
        );
    expect(res.id, '2');
    final list = c.read(catalogNotifierProvider).value!;
    expect(list.length, 2);
  });

  test('createProduct error preserves list', () async {
    when(() => getProducts()).thenAnswer((_) async => [p('1')]);
    when(
      () => createProduct(
        name: any(named: 'name'),
        sku: any(named: 'sku'),
        category: any(named: 'category'),
        price: any(named: 'price'),
        stockQuantity: any(named: 'stockQuantity'),
        description: any(named: 'description'),
      ),
    ).thenThrow(ProductNotFoundFailure('Not found'));
    final c = make();
    addTearDown(c.dispose);
    await c.read(catalogNotifierProvider.future);
    await expectLater(
      c
          .read(catalogNotifierProvider.notifier)
          .createProduct(
            name: 'n',
            sku: 's',
            category: 'c',
            price: 1,
            stockQuantity: 5,
          ),
      throwsA(isA<ProductNotFoundFailure>()),
    );
    expect(c.read(catalogNotifierProvider).value!.length, 1);
  });

  test('updateStock replaces', () async {
    when(() => getProducts()).thenAnswer((_) async => [p('1')]);
    when(() => updateStock(productId: '1', stockQuantity: 3))
        .thenAnswer((_) async => p('1', stock: 3));
    final c = make();
    addTearDown(c.dispose);
    await c.read(catalogNotifierProvider.future);
    await c
        .read(catalogNotifierProvider.notifier)
        .updateStock(productId: '1', stockQuantity: 3);
    expect(c.read(catalogNotifierProvider).value!.first.stockQuantity, 3);
  });

  test('toggleAvailability replaces', () async {
    when(() => getProducts()).thenAnswer((_) async => [p('1')]);
    when(() => toggleAvailability(productId: '1', isActive: false))
        .thenAnswer((_) async => p('1', active: false));
    final c = make();
    addTearDown(c.dispose);
    await c.read(catalogNotifierProvider.future);
    await c
        .read(catalogNotifierProvider.notifier)
        .toggleAvailability(productId: '1', isActive: false);
    expect(c.read(catalogNotifierProvider).value!.first.isActive, false);
  });
}
