import 'package:core_di/core_di.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../features/catalog/data/datasources/fake_catalog_interceptor.dart';
import 'injection.config.dart';

@InjectableInit(
  externalPackageModulesBefore: [ExternalModule(CoreDiPackageModule)],
)
Future<void> configureDependencies(String environment) async {
  await getIt.init(environment: environment);
  final dio = getIt<Dio>();
  final fakeCatalogInterceptor = getIt<FakeCatalogInterceptor>();
  if (!dio.interceptors.contains(fakeCatalogInterceptor)) {
    dio.interceptors.add(fakeCatalogInterceptor);
  }
}
