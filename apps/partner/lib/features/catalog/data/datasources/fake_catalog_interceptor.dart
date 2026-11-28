import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FakeCatalogInterceptor extends Interceptor {
  final List<Map<String, dynamic>> _products = [
    _p('p1', 'Widget A', 'SKU-001', 'Tools', 9.99, 10, true),
    _p('p2', 'Widget B', 'SKU-002', 'Tools', 19.99, 3, true),
    _p('p3', 'Gadget C', 'SKU-003', 'Gadgets', 29.99, 0, true),
    _p('p4', 'Gadget D', 'SKU-004', 'Gadgets', 39.99, 2, false),
    _p('p5', 'Thing E', 'SKU-005', 'Misc', 4.99, 5, true),
    _p('p6', 'Thing F', 'SKU-006', 'Misc', 14.99, 20, true),
  ];

  static Map<String, dynamic> _p(
    String id,
    String name,
    String sku,
    String category,
    double price,
    int stock,
    bool active,
  ) => {
    'id': id,
    'name': name,
    'sku': sku,
    'category': category,
    'price': price,
    'stockQuantity': stock,
    'isActive': active,
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    if (path.endsWith('/partner/products') && options.method == 'GET') {
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: _products.map((p) => Map<String, dynamic>.from(p)).toList(),
        ),
      );
      return;
    }
    if (path.endsWith('/partner/products') && options.method == 'POST') {
      final data = _parseData(options.data);
      final sku = data['sku'] as String? ?? '';
      if (_products.any((p) => p['sku'] == sku)) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 409,
              data: {'error': 'Duplicate SKU'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
      final price = (data['price'] as num?)?.toDouble() ?? 0;
      final stock = data['stockQuantity'] as int? ?? 0;
      if (price <= 0 || stock < 0) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 400,
              data: {'error': 'Invalid product'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
      final newProduct = {
        'id': 'p${_products.length + 1}',
        'name': data['name'],
        'sku': sku,
        'category': data['category'],
        'price': price,
        'stockQuantity': stock,
        'isActive': data['isActive'] ?? true,
        'description': data['description'],
      };
      _products.add(newProduct);
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 201,
          data: Map<String, dynamic>.from(newProduct),
        ),
      );
      return;
    }
    final stockMatch = RegExp(r'/partner/products/([^/]+)/stock$')
        .firstMatch(path);
    if (stockMatch != null && options.method == 'PATCH') {
      final id = stockMatch.group(1);
      final idx = _products.indexWhere((p) => p['id'] == id);
      if (idx == -1) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {'error': 'Not found'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
      final data = _parseData(options.data);
      final stock = data['stockQuantity'] as int? ?? 0;
      if (stock < 0) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 400,
              data: {'error': 'Invalid stock'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
      _products[idx]['stockQuantity'] = stock;
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: Map<String, dynamic>.from(_products[idx]),
        ),
      );
      return;
    }
    final statusMatch = RegExp(r'/partner/products/([^/]+)/status$')
        .firstMatch(path);
    if (statusMatch != null && options.method == 'PATCH') {
      final id = statusMatch.group(1);
      final idx = _products.indexWhere((p) => p['id'] == id);
      if (idx == -1) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {'error': 'Not found'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
        return;
      }
      final data = _parseData(options.data);
      _products[idx]['isActive'] =
          data['isActive'] as bool? ?? _products[idx]['isActive'];
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: Map<String, dynamic>.from(_products[idx]),
        ),
      );
      return;
    }
    handler.next(options);
  }

  Map<String, dynamic> _parseData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      try {
        return jsonDecode(data) as Map<String, dynamic>;
      } catch (_) {
        return {};
      }
    }
    return {};
  }
}
