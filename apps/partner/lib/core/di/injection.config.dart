// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:core_di/core_di.dart' as _i472;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:partner/features/catalog/data/datasources/catalog_remote_data_source.dart'
    as _i1019;
import 'package:partner/features/catalog/data/datasources/fake_catalog_interceptor.dart'
    as _i793;
import 'package:partner/features/catalog/data/repositories/catalog_repository_impl.dart'
    as _i767;
import 'package:partner/features/catalog/domain/repositories/catalog_repository.dart'
    as _i65;
import 'package:partner/features/catalog/domain/usecases/create_product_usecase.dart'
    as _i513;
import 'package:partner/features/catalog/domain/usecases/get_products_usecase.dart'
    as _i300;
import 'package:partner/features/catalog/domain/usecases/toggle_availability_usecase.dart'
    as _i827;
import 'package:partner/features/catalog/domain/usecases/update_stock_usecase.dart'
    as _i334;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i472.CoreDiPackageModule().init(gh);
    gh.lazySingleton<_i793.FakeCatalogInterceptor>(
      () => _i793.FakeCatalogInterceptor(),
    );
    gh.lazySingleton<_i1019.CatalogRemoteDataSource>(
      () => _i1019.CatalogRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i65.CatalogRepository>(
      () => _i767.CatalogRepositoryImpl(gh<_i1019.CatalogRemoteDataSource>()),
    );
    gh.factory<_i513.CreateProductUseCase>(
      () => _i513.CreateProductUseCase(gh<_i65.CatalogRepository>()),
    );
    gh.factory<_i300.GetProductsUseCase>(
      () => _i300.GetProductsUseCase(gh<_i65.CatalogRepository>()),
    );
    gh.factory<_i827.ToggleAvailabilityUseCase>(
      () => _i827.ToggleAvailabilityUseCase(gh<_i65.CatalogRepository>()),
    );
    gh.factory<_i334.UpdateStockUseCase>(
      () => _i334.UpdateStockUseCase(gh<_i65.CatalogRepository>()),
    );
    return this;
  }
}
