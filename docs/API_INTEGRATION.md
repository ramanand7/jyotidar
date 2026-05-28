# Jyotish Darshan - API Integration Documentation

## Overview

This document describes the API integration architecture implemented in the Jyotish Darshan Flutter app. The integration follows production-level best practices including:

- **Clean Architecture** with separation of concerns
- **Repository Pattern** for data abstraction
- **Factory Pattern** for switching between data sources
- **Caching Layer** for offline support and performance
- **Error Handling** with custom exceptions
- **Feature Flag** for toggling between mock and API data

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         UI Layer                                 │
│              (Pages, Widgets, BLoCs)                            │
└─────────────────────────┬───────────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────────┐
│                      Use Cases                                   │
│    (GetTodayRashifalUseCase, GetTodayPanchangUseCase, etc.)     │
└─────────────────────────┬───────────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────────┐
│                   RashifalRepository                             │
│                    (Interface)                                   │
└─────────────┬───────────────────────────────────┬───────────────┘
              │                                   │
              │ useApiData = false                │ useApiData = true
              ▼                                   ▼
┌─────────────────────────┐     ┌────────────────────────────────┐
│ MockRashifalRepositoryImpl│    │  ApiRashifalRepositoryImpl    │
│   (Static Mock Data)    │     │                                │
└─────────────────────────┘     └──────────────┬─────────────────┘
                                               │
                                ┌──────────────▼─────────────────┐
                                │      JyotishApiService         │
                                │   (API Endpoint Handlers)      │
                                └──────────────┬─────────────────┘
                                               │
                                ┌──────────────▼─────────────────┐
                                │         ApiClient              │
                                │   (Dio + Interceptors)         │
                                └──────────────┬─────────────────┘
                                               │
                                ┌──────────────▼─────────────────┐
                                │   Java Spring Boot Backend     │
                                │    http://localhost:8080       │
                                └────────────────────────────────┘
```

---

## File Structure

```
lib/core/
├── api/
│   ├── api.dart                    # Barrel export file
│   ├── api_client.dart             # Dio HTTP client with interceptors
│   ├── api_config.dart             # Configuration (URLs, keys, timeouts)
│   ├── api_exceptions.dart         # Custom exception classes
│   ├── device_info_provider.dart   # Device ID generation/persistence
│   ├── jyotish_api_service.dart    # API endpoint service methods
│   ├── local_cache_manager.dart    # Cache management using SharedPreferences
│   └── models/
│       └── api_response_models.dart # DTOs for API responses
├── data/
│   ├── mock_data_repository.dart   # Static mock data
│   ├── mock_repository_impl.dart   # Mock repository implementation
│   ├── api_repository_impl.dart    # API repository implementation
│   └── data_source_factory.dart    # Factory for switching data sources
└── di/
    └── injection.dart              # Dependency injection configuration
```

---

## How to Switch Between Mock and API Data

### Method 1: Settings Page Toggle
Users can toggle between mock and API data directly in the app's Settings page using the "API Data" switch.

### Method 2: Programmatically
```dart
import 'package:jyotish_darshan/core/di/injection.dart';
import 'package:jyotish_darshan/core/data/data_source_factory.dart';

// Get the factory
final factory = getIt<DataSourceFactory>();

// Check current mode
print('Using API: ${factory.isUsingApiData}');

// Switch to API mode
await factory.setDataSourceType(DataSourceType.api);

// Switch to Mock mode
await factory.setDataSourceType(DataSourceType.mock);

// Toggle
await factory.toggleDataSource();
```

---

## API Endpoints

| Endpoint | Method | Description | Rate Limit |
|----------|--------|-------------|------------|
| `/api/v1/daily-bundle` | GET | Panchang + all 12 rashifals | 10/hour |
| `/api/v1/data-check` | GET | Check if data changed | 50/hour |
| `/api/v1/festivals` | GET | All festivals for a year | 5/hour |
| `/api/v1/festivals-check` | GET | Check if festivals changed | 20/hour |
| `/api/v1/calendar-day` | GET | Panchang + festivals for a date | 30/hour |

---

## Configuration

### API Environment

Edit `lib/core/api/api_config.dart` to change the environment:

```dart
/// Current environment (change for different builds)
static const ApiEnvironment environment = ApiEnvironment.development;
```

### Available Environments

| Environment | Base URL |
|-------------|----------|
| development | `http://localhost:8080` |
| staging | `https://staging-api.jyotishdarshan.com` |
| production | `https://api.jyotishdarshan.com` |

### API Keys

```dart
static const Map<ApiEnvironment, String> _apiKeys = {
  ApiEnvironment.development: 'jd_dev_key',
  ApiEnvironment.staging: 'jd_staging_key',
  ApiEnvironment.production: 'jd_prod_android_key',
};
```

---

## Caching Strategy

### Cache Durations

| Data Type | Duration |
|-----------|----------|
| Daily Bundle | 1 hour |
| Festivals | 7 days |
| Calendar Day | 4 hours |
| Data Check Cooldown | 5 minutes |

### Cache Flow

1. Check if valid cache exists
2. If yes, return cached data + background refresh check
3. If no, fetch from API
4. Store in cache with hash
5. On subsequent requests, use cache until expired

---

## Error Handling

### Error Types

| Exception | Description |
|-----------|-------------|
| `ApiException` | Generic API error with code and message |
| `NetworkException` | No internet connection |
| `TimeoutException` | Request timeout |
| `ParseException` | Response parsing failed |

### Error Codes (from Backend)

| HTTP | Code | Message |
|------|------|---------|
| 400 | 1001 | Invalid date format |
| 400 | 1002 | Date out of range |
| 401 | 2001 | Invalid API key |
| 404 | 3001 | No panchang data for date |
| 429 | 4001 | Rate limit exceeded |
| 500 | 5001 | Internal server error |

---

## Testing the Integration

### 1. Start the Backend Server

```bash
# Using Docker
cd /path/to/jyotish-darshan-backend
docker compose up --build

# Or locally
./mvnw spring-boot:run
```

### 2. Verify API is Running

```bash
curl http://localhost:8080/actuator/health
```

### 3. Test API Call

```bash
curl -H "X-Api-Key: jd_dev_key" \
     -H "X-Device-Id: test-device-001" \
     -H "X-Platform: android" \
     -H "X-App-Version: 1.0.0" \
     "http://localhost:8080/api/v1/daily-bundle?date=2026-04-03"
```

### 4. Enable API Mode in App

1. Run the Flutter app
2. Go to Settings
3. Toggle "API Data" switch ON
4. Navigate back to home to see API data

---

## Debugging

### Enable Debug Logging

In debug mode, all API requests/responses are logged to the console. Look for:

```
┌───────────────────────────────────────────────────────────
│ 🌐 REQUEST: GET http://localhost:8080/api/v1/daily-bundle
│ Headers: {...}
│ Query: {date: 2026-04-03}
└───────────────────────────────────────────────────────────
```

### Common Issues

1. **Connection Refused**: Ensure backend is running
2. **401 Unauthorized**: Check API key in config
3. **Timeout**: Increase timeout in `ApiConfig`
4. **CORS Error**: Backend should allow app origin

---

## Production Checklist

- [ ] Update `ApiEnvironment` to `production`
- [ ] Set correct production API key
- [ ] Test all endpoints with production server
- [ ] Verify cache works correctly
- [ ] Test offline fallback behavior
- [ ] Monitor error rates and performance

---

## Dependencies

The following packages are used for API integration:

```yaml
dependencies:
  dio: ^5.3.4          # HTTP client
  dartz: ^0.10.1       # Functional programming (Either type)
  shared_preferences: ^2.2.2  # Local cache storage
  intl: ^0.20.2        # Date formatting
  get_it: ^7.6.4       # Dependency injection
```

