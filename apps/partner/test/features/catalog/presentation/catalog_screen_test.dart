import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:partner/features/catalog/domain/entities/product.dart';
import 'package:partner/features/catalog/domain/usecases/create_product_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/get_products_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/toggle_availability_usecase.dart';
import 'package:partner/features/catalog/domain/usecases/update_stock_usecase.dart';
import 'package:partner/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:partner/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:partner/flavors.dart';

class _MockGetProducts extends Mock implements GetProductsUseCase {}

class _MockCreateProduct extends Mock implements CreateProductUseCase {}

class _MockUpdateStock extends Mock implements UpdateStockUseCase {}

class _MockToggleAvailability extends Mock
    implements ToggleAvailabilityUseCase {}

void main() {
  setUpAll(() => F.appFlavor = Flavor.dev);

  late _MockGetProducts getProducts;
  late _MockCreateProduct createProduct;
  late _MockUpdateStock updateStock;
  late _MockToggleAvailability toggleAvailability;

  final seededProducts = [
    const Product(
      id: 'p1',
      name: 'Espresso Grinder',
      sku: 'SKU-101',
      category: 'Kitchen',
      price: 89.0,
      stockQuantity: 10,
      isActive: true,
    ),
    const Product(
      id: 'p2',
      name: 'Travel Mug',
      sku: 'SKU-102',
      category: 'Kitchen',
      price: 24.5,
      stockQuantity: 3,
      isActive: true,
    ),
    const Product(
      id: 'p3',
      name: 'Old Filter',
      sku: 'SKU-103',
      category: 'Accessories',
      price: 9.0,
      stockQuantity: 0,
      isActive: false,
    ),
  ];

  setUp(() {
    getProducts = _MockGetProducts();
    createProduct = _MockCreateProduct();
    updateStock = _MockUpdateStock();
    toggleAvailability = _MockToggleAvailability();
    when(() => getProducts()).thenAnswer((_) async => seededProducts);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        getProductsUseCaseProvider.overrideWithValue(getProducts),
        createProductUseCaseProvider.overrideWithValue(createProduct),
        updateStockUseCaseProvider.overrideWithValue(updateStock),
        toggleAvailabilityUseCaseProvider.overrideWithValue(toggleAvailability),
      ],
      child: MaterialApp(theme: AuraTheme.light(), home: const CatalogScreen()),
    );
  }

  testWidgets('renders summary counts, products, search, and filters', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Total 3'), findsOneWidget);
    expect(find.text('Low 1'), findsOneWidget);
    expect(find.text('Out 1'), findsOneWidget);
    expect(find.text('Inactive 1'), findsOneWidget);
    expect(find.byKey(const Key('product_card_p1')), findsOneWidget);
    expect(find.byKey(const Key('product_card_p2')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('catalog_search_input')),
      'SKU-102',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_card_p1')), findsNothing);
    expect(find.byKey(const Key('product_card_p2')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('catalog_search_input')), '');
    await tester.tap(find.byKey(const Key('filter_outOfStock')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_card_p3')), findsOneWidget);
    expect(find.byKey(const Key('product_card_p1')), findsNothing);
  });

  testWidgets('increments stock and toggles availability', (tester) async {
    when(
      () => updateStock(productId: 'p1', stockQuantity: 11),
    ).thenAnswer((_) async => seededProducts.first.copyWith(stockQuantity: 11));
    when(
      () => toggleAvailability(productId: 'p1', isActive: false),
    ).thenAnswer((_) async => seededProducts.first.copyWith(isActive: false));

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('increment_stock_p1')));
    await tester.pumpAndSettle();
    expect(find.text('11'), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggle_active_p1')));
    await tester.pumpAndSettle();
    expect(find.text('Inactive 2'), findsOneWidget);
  });

  testWidgets('validates and submits new product from bottom sheet', (
    tester,
  ) async {
    when(
      () => createProduct(
        name: 'Pour Over Kettle',
        sku: 'SKU-200',
        category: 'Kitchen',
        price: 54.0,
        stockQuantity: 8,
        description: null,
      ),
    ).thenAnswer(
      (_) async => const Product(
        id: 'p4',
        name: 'Pour Over Kettle',
        sku: 'SKU-200',
        category: 'Kitchen',
        price: 54.0,
        stockQuantity: 8,
      ),
    );

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('catalog_add_fab')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_product_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('add_product_name')),
      'Pour Over Kettle',
    );
    await tester.enterText(find.byKey(const Key('add_product_sku')), 'SKU-200');
    await tester.enterText(
      find.byKey(const Key('add_product_category')),
      'Kitchen',
    );
    await tester.enterText(find.byKey(const Key('add_product_price')), '54');
    await tester.enterText(find.byKey(const Key('add_product_stock')), '8');
    await tester.ensureVisible(find.byKey(const Key('add_product_submit')));
    await tester.tap(find.byKey(const Key('add_product_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Total 4'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('product_card_p4')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('product_card_p4')), findsOneWidget);
  });
}
