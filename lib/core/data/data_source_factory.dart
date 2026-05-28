/// Data Source Factory
/// 
/// Factory pattern implementation for switching between API and Mock data sources.
/// Uses the `useApiData` flag from FeatureFlags to determine which repository to use.
library;

import 'package:shared_preferences/shared_preferences.dart';

import '../config/feature_flags.dart';
import '../usecases/rashifal_usecases.dart';
import '../api/jyotish_api_service.dart';
import '../api/local_cache_manager.dart';
import 'mock_repository_impl.dart';
import 'api_repository_impl.dart';

/// Data Source Type enum
enum DataSourceType {
  /// Use local mock data (offline, static)
  mock,
  
  /// Use API data (online, dynamic)
  api,
}

/// Data Source Factory
/// 
/// Creates the appropriate repository based on feature flag configuration.
/// This enables seamless switching between mock and API data sources
/// by simply changing the flag in `FeatureFlags.useApiData`.
class DataSourceFactory {
  final SharedPreferences _prefs;
  
  // Cached instances
  MockRashifalRepositoryImpl? _mockRepository;
  ApiRashifalRepositoryImpl? _apiRepository;
  JyotishApiService? _apiService;
  LocalCacheManager? _cacheManager;

  DataSourceFactory(this._prefs);

  /// Get the current data source type based on feature flag
  DataSourceType get currentDataSourceType {
    return FeatureFlags.useApiData ? DataSourceType.api : DataSourceType.mock;
  }

  /// Check if using API data (based on feature flag)
  bool get isUsingApiData => FeatureFlags.useApiData;

  /// Get the appropriate repository based on feature flag
  RashifalRepository getRepository() {
    if (isUsingApiData) {
      return _getApiRepository();
    }
    return _getMockRepository();
  }

  /// Get mock repository (creates lazily)
  MockRashifalRepositoryImpl _getMockRepository() {
    _mockRepository ??= MockRashifalRepositoryImpl();
    return _mockRepository!;
  }

  /// Get API repository (creates lazily)
  ApiRashifalRepositoryImpl _getApiRepository() {
    _apiService ??= JyotishApiService();
    _cacheManager ??= LocalCacheManager(_prefs);
    
    _apiRepository ??= ApiRashifalRepositoryImpl(
      apiService: _apiService!,
      cacheManager: _cacheManager!,
      prefs: _prefs,
    );
    
    return _apiRepository!;
  }

  /// Get the API service directly (for advanced use cases)
  JyotishApiService get apiService {
    _apiService ??= JyotishApiService();
    return _apiService!;
  }

  /// Get the cache manager directly (for advanced use cases)
  LocalCacheManager get cacheManager {
    _cacheManager ??= LocalCacheManager(_prefs);
    return _cacheManager!;
  }

  /// Clear all cached instances
  void clearCache() {
    _mockRepository = null;
    _apiRepository = null;
  }
}

/// Extension to get extended API repository functionality
extension DataSourceFactoryExtension on DataSourceFactory {
  /// Get API repository if using API, otherwise returns null
  ApiRashifalRepositoryImpl? get apiRepositoryOrNull {
    if (isUsingApiData) {
      return _getApiRepository();
    }
    return null;
  }
}

