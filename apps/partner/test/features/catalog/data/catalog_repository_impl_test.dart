import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:partner/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:partner/features/catalog/data/models/product_model.dart';
import 'package:partner/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:partner/features/catalog/domain/failures/catalog_failure.dart';

class MockCatalogRemoteDataSource extends Mock
    implements CatalogRemoteDataSource {}

void main() {
  late MockCatalogRemoteDataSource remote;
  late CatalogRepositoryImpl repo;

  const model = ProductModel(
    id: 'p1',
    name: 'Wireless Headphones',
    sku: 'SKU-001',
    category: 'Electronics',
    price: 79.99,
    stockQuantity: 12,
    isActive: true,
    description: 'Noise-cancelling',
  );

  DioException dioStatus(int statusCode) => DioException(
    requestOptions: RequestOptions(path: '/partner/products'),
    response: Response(
      requestOptions: RequestOptions(path: '/partner/products'),
      statusCode: statusCode,
    ),
    type: DioExceptionType.badResponse,
  );

  setUp(() {
    remote = MockCatalogRemoteDataSource();
    repo = CatalogRepositoryImpl(remote);
  });

  group('CatalogRepositoryImpl', () {
    test('getProducts maps models to domain entities', () async {
      when(() => remote.getProducts()).thenAnswer((_) async => [model]);

      final result = await repo.getProducts();

      expect(result, hasLength(1));
      expect(result.first.id, 'p1');
      expect(result.first.name, 'Wireless Headphones');
      expect(result.first.stockQuantity, 12);
    });

    test('createProduct returns mapped entity', () async {
      when(
        () => remote.createProduct(
          name: 'Wireless Headphones',
          sku: 'SKU-001',
          category: 'Electronics',
          price: 79.99,
          stockQuantity: 12,
          description: 'Noise-cancelling',
        ),
      ).thenAnswer((_) async => model);

      final created = await repo.createProduct(
        name: 'Wireless Headphones',
        sku: 'SKU-001',
        category: 'Electronics',
        price: 79.99,
        stockQuantity: 12,
        description: 'Noise-cancelling',
      );

      expect(created.sku, 'SKU-001');
      expect(created.price, 79.99);
    });

    test('createProduct maps 409 to DuplicateSkuFailure', () async {
      when(
        () => remote.createProduct(
          name: any(named: 'name'),
          sku: any(named: 'sku'),
          category: any(named: 'category'),
          price: any(named: 'price'),
          stockQuantity: any(named: 'stockQuantity'),
          description: any(named: 'description'),
        ),
      ).thenThrow(dioStatus(409));

      await expectLater(
        repo.createProduct(
          name: 'Test',
          sku: 'SKU-001',
          category: 'Electronics',
          price: 10,
          stockQuantity: 1,
        ),
        throwsA(isA<DuplicateSkuFailure>()),
      );
    });

    test('updateStock maps 404 to ProductNotFoundFailure and 400 to InvalidProductFailure', () async {
      when(() => remote.updateStock(productId: 'missing', stockQuantity: 5))
          .thenThrow(dioStatus(404));
      when(() => remote.updateStock(productId: 'p1', stockQuantity: -1))
          .thenThrow(dioStatus(400));

      await expectLater(
        repo.updateStock(productId: 'missing', stockQuantity: 5),
        throwsA(isA<ProductNotFoundFailure>()),
      );
      await expectLater(
        repo.updateStock(productId: 'p1', stockQuantity: -1),
        throwsA(isA<InvalidProductFailure>()),
      );
    });

    test('toggleAvailability updates and maps network errors', () async {
      when(() => remote.toggleAvailability(productId: 'p1', isActive: false))
          .thenAnswer(
            (_) async => const ProductModel(
              id: 'p1',
              name: 'Wireless Headphones',
              sku: 'SKU-001',
              category: 'Electronics',
              price: 79.99,
              stockQuantity: 12,
              isActive: false,
            ),
          );

      final updated = await repo.toggleAvailability(
        productId: 'p1',
        isActive: false,
      );
      expect(updated.isActive, isFalse);

      when(() => remote.getProducts()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/partner/products'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      await expectLater(
        repo.getProducts(),
        throwsA(isA<CatalogNetworkFailure>()),
      );
    });
  });
}
