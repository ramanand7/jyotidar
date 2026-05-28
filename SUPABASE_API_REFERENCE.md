# Flutter API Calling — Supabase vs Old Spring Boot

## Quick Reference for Developers

### Before (Spring Boot + Dio)
```dart
// OLD: In any repository or BLoC
import 'package:dio/dio.dart';
import 'api_config.dart';

final dio = Dio(BaseOptions(
  baseUrl: ApiConfig.apiBaseUrl,  // http://localhost:8080/api/v1
  headers: {
    'X-Api-Key': ApiConfig.apiKey,
    'Content-Type': 'application/json',
  },
));

// Make request
final response = await dio.get(
  '/daily-bundle',
  queryParameters: {'date': '2026-05-19'},
);
final data = response.data['data'];
```

### After (Supabase)
```dart
// NEW: Supabase handles auth automatically
import 'package:supabase_flutter/supabase_flutter.dart';

// Already initialized in main.dart:
// await Supabase.initialize(url: '...', anonKey: '...');

// Call RPC function
final result = await Supabase.instance.client.rpc(
  'get_daily_bundle',
  params: {'p_date': '2026-05-19'},
);
final data = result;  // No wrapper needed
```

---

## API Call Comparison

### Endpoint: Get Daily Bundle

#### Old (Spring Boot)
```dart
// DioException → ApiException mapping
try {
  final response = await dio.get(
    '/daily-bundle',
    queryParameters: {'date': dateStr},
  );
  final data = response.data as Map<String, dynamic>;
  return ApiResponse.fromJson(data, DailyBundleDTO.fromJson);
} on DioException catch (e) {
  throw _handleDioError(e);
} catch (e) {
  throw ApiException(message: e.toString());
}
```

#### New (Supabase)
```dart
// PostgrestException → ApiException mapping
try {
  final result = await _supabase.rpc(
    'get_daily_bundle',
    params: {'p_date': dateStr},
  );
  final bundle = DailyBundleDTO.fromJson(result as Map<String, dynamic>);
  return ApiResponse(
    success: true,
    code: 200,
    data: bundle,
    dataHash: hashFromDatabase,
  );
} on PostgrestException catch (e) {
  throw ApiException(code: 404, message: e.message);
} catch (e) {
  throw ApiException(message: e.toString());
}
```

---

## Query Parameters

### Old (Dio)
```dart
// Query strings in URL
await dio.get(
  '/daily-bundle',
  queryParameters: {
    'date': '2026-05-19',
    'lat': 28.6139,
    'lon': 77.2090,
  },
);
// → GET /api/v1/daily-bundle?date=2026-05-19&lat=28.6139&lon=77.2090
```

### New (Supabase RPC)
```dart
// Parameters in RPC call
await Supabase.instance.client.rpc(
  'get_daily_bundle',
  params: {
    'p_date': '2026-05-19',
    'p_lat': 28.6139,
    'p_lon': 77.2090,
  },
);
// → SELECT get_daily_bundle(p_date, p_lat, p_lon)
```

---

## Error Handling

### Old (DioException)
```dart
try {
  await dio.get('/endpoint');
} on DioException catch (e) {
  if (e.type == DioExceptionType.connectionTimeout) {
    // Handle timeout
  }
  if (e.response?.statusCode == 404) {
    // Handle not found
  }
}
```

### New (PostgrestException → ApiException)
```dart
try {
  await Supabase.instance.client.rpc('function_name');
} on PostgrestException catch (e) {
  final code = int.tryParse(e.code ?? '500') ?? 500;
  if (code == 404) {
    // Handle not found
  }
}
```

---

## Authenticated Requests

### Old (X-Api-Key Header)
```dart
// Set once on Dio instance
final dio = Dio(BaseOptions(
  headers: {
    'X-Api-Key': 'jd_dev_key',  // Hardcoded in code ❌
  },
));

// All requests use this key
await dio.get('/daily-bundle');
```

### New (Supabase Anon Key via RLS)
```dart
// Set once in main.dart
await Supabase.initialize(
  url: 'https://xxx.supabase.co',
  anonKey: 'eyJhbGci...', // From Supabase Dashboard
);

// Supabase RLS automatically allows/blocks based on:
// - is_published = true → visible to anon
// - is_published = false → blocked (403)
// - No authentication needed ✅
```

---

## No More Interceptors Needed

### Old (Dio Interceptors)
```dart
dio.interceptors.add(
  InterceptorsWrapper(
    onRequest: (options, handler) {
      options.headers['X-Device-Id'] = deviceId;
      options.headers['X-App-Version'] = '1.0.0';
      return handler.next(options);
    },
    onError: (error, handler) {
      // Log error
      return handler.next(error);
    },
  ),
);
```

### New (Supabase - Automatic)
```dart
// Headers are handled by Supabase SDK
// RLS policies handle authorization
// Logging is optional (recommend Firebase Analytics)

// No interceptor code needed! 🎉
```

---

## Direct Table Queries (Advanced)

If you need to query tables directly (not via RPC):

```dart
// Get rashi master (static data)
final rashis = await Supabase.instance.client
    .from('rashi_master')
    .select('*')
    .order('rashi_number');

// Get specific date's panchang
final panchang = await Supabase.instance.client
    .from('daily_panchang')
    .select('*')
    .eq('panchang_date', '2026-05-19')
    .eq('is_published', true)
    .maybeSingle();

// Get festivals for a year
final festivals = await Supabase.instance.client
    .from('festivals')
    .select('*')
    .eq('festival_year', 2026)
    .order('festival_date');
```

---

## Streaming (Realtime Updates - Optional)

Supabase supports realtime subscriptions:

```dart
// Subscribe to changes
Supabase.instance.client
  .from('daily_rashifal')
  .on(RealtimeListenTypes.postgresChanges, 
     postgres: PostgresChangePayload(
      event: '*',
      schema: 'public',
      table: 'daily_rashifal',
      filter: 'rashifal_date=eq.2026-05-19',
    ),
    callback: (payload) {
      print('Data changed: ${payload.newRecord}');
    }
  )
  .subscribe();
```

(Not currently used, but available if you want live updates)

---

## Response Format (DTO Parsing)

### Old Format (from Spring Boot)
```json
{
  "success": true,
  "code": 200,
  "message": "OK",
  "data": {
    "date": "2026-05-19",
    "panchang": { ... },
    "rashifal": { "mesh": { ... }, ... }
  },
  "timestamp": "2026-05-19T...",
  "dataHash": "abc123..."
}
```

### New Format (from Supabase RPC)
```json
{
  "date": "2026-05-19",
  "panchang": { ... },
  "rashifal": { "mesh": { ... }, ... }
}
```

**DTOs automatically handle both** ✅

---

## Dependency Injection Setup

### Old
```dart
// DI setup with Dio
final dio = Dio(BaseOptions(
  baseUrl: ApiConfig.apiBaseUrl,
  headers: {...},
));
getIt.registerSingleton<Dio>(dio);
getIt.registerSingleton<ApiService>(() => ApiService(getIt<Dio>()));
```

### New
```dart
// DI setup with Supabase
// (Supabase is global - accessed via Supabase.instance.client)
getIt.registerLazySingleton<JyotishApiService>(() => JyotishApiService());
// That's it! Supabase is already initialized in main.dart
```

---

## Summary of Migration

| Aspect | Before | After |
|--------|--------|-------|
| HTTP Client | Dio | Supabase Flutter SDK |
| Auth Method | X-Api-Key header | Supabase anon key |
| Query Method | REST endpoints | RPC functions |
| Error Type | DioException | PostgrestException |
| Caching | Manual | LocalCacheManager (unchanged) |
| Interceptors | Custom code | Built-in |
| Real-time | Not available | Available (optional) |
| Database | Local PostgreSQL | Hosted PostgreSQL |
| Deployment | Self-hosted Java | Serverless |

---

## Key Takeaway

**Your code doesn't need to change.** 

The repository and BLoC layers are completely decoupled from the API implementation. The migration to Supabase was done entirely in `JyotishApiService` — a single file.

- ✅ All DTOs parse the same way
- ✅ All error handling works
- ✅ All cache logic is unchanged
- ✅ All UI code is unaffected

**The app "just works"** with Supabase! 🚀

