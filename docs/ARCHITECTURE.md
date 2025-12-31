# TradesMate Architecture Documentation

## Overview
TradesMate is a Flutter-based mobile application for managing trades, jobs, customers, and technicians. This document outlines the application's architecture, design patterns, and technical decisions.

## Architecture Pattern

### Clean Architecture Layers
The application follows a **layered architecture** approach with the following layers:

```
┌─────────────────────────────────────┐
│     Presentation Layer (UI)         │
│  - Screens/Pages                    │
│  - Widgets                          │
│  - State Management                 │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│     Business Logic Layer            │
│  - Services                         │
│  - Use Cases                        │
│  - Validators                       │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│     Data Layer                      │
│  - Models                           │
│  - Repositories                     │
│  - API Clients                      │
│  - Local Storage                    │
└─────────────────────────────────────┘
```

## Project Structure

```
lib/
├── com/tradesmate/app/
│   ├── models/              # Data models
│   │   ├── business.dart
│   │   ├── customer.dart
│   │   ├── job.dart
│   │   └── ...
│   ├── services/            # Business logic & API services
│   │   ├── auth_service.dart
│   │   ├── customer_service.dart
│   │   ├── job_service.dart
│   │   └── ...
│   ├── screens/             # UI screens
│   │   ├── home/
│   │   ├── auth/
│   │   ├── customers/
│   │   └── ...
│   ├── widgets/             # Reusable widgets
│   │   ├── common/
│   │   └── ...
│   └── utils/               # Utilities & helpers
│       ├── validators.dart
│       └── ...
├── config/                  # Configuration
│   ├── api_config.dart
│   └── app_config.dart
└── main.dart               # Entry point
```

## Core Components

### 1. Data Models
**Location**: `lib/com/tradesmate/app/models/`

**Purpose**: Define the structure of data entities used throughout the app.

**Key Models**:
- `Business`: Represents a business entity
- `Customer`: Customer information
- `Job`: Job/task details
- `Technician`: Technician information
- `User`: User profile and authentication data

**Pattern**: 
- Models use `fromJson()` factory constructors for deserialization
- Models use `toJson()` methods for serialization
- Immutable data classes where possible

### 2. Services
**Location**: `lib/com/tradesmate/app/services/`

**Purpose**: Handle business logic and API communication.

**Key Services**:
- `AuthService`: Authentication and authorization
- `CustomerService`: Customer management
- `JobService`: Job management
- `TechnicianService`: Technician management
- `UserService`: User profile and preferences

**Pattern**:
- Singleton pattern for service instances
- Async/await for API calls
- Error handling with try-catch
- Return typed responses

### 3. API Configuration
**Location**: `lib/config/api_config.dart`

**Purpose**: Centralize API endpoints and configuration.

**Structure**:
```dart
class ApiConfig {
  static const String baseUrl = 'https://api.example.com';
  static const String authEndpoint = '/auth';
  static const String customersEndpoint = '/customers';
  // ... more endpoints
}
```

### 4. State Management
**Current Approach**: Provider/setState (to be confirmed)

**Planned Improvements**:
- Consider migrating to Riverpod or Bloc for better state management
- Implement proper state separation
- Add state persistence where needed

## Data Flow

### API Request Flow
```
User Action (UI)
    ↓
State Management
    ↓
Service Layer
    ↓
API Client
    ↓
HTTP Request
    ↓
Backend API
    ↓
HTTP Response
    ↓
Model Deserialization
    ↓
Service Layer Processing
    ↓
State Update
    ↓
UI Update
```

### Authentication Flow
```
1. User enters credentials
2. AuthService.login() called
3. API request to /auth/login
4. Receive access token & refresh token
5. Store tokens securely (UserService)
6. Update authentication state
7. Navigate to home screen
8. Attach token to subsequent requests
```

## Design Patterns

### 1. Singleton Pattern
Used for services to ensure single instance throughout app lifecycle.

```dart
class CustomerService {
  static final CustomerService _instance = CustomerService._internal();
  factory CustomerService() => _instance;
  CustomerService._internal();
}
```

### 2. Factory Pattern
Used in models for object creation from JSON.

```dart
factory Business.fromJson(Map<String, dynamic> json) {
  return Business(
    id: json['id'],
    name: json['name'],
    // ...
  );
}
```

### 3. Repository Pattern
(To be implemented) - Abstract data sources for better testability.

## API Integration

### Authentication
- **Type**: Bearer Token / Token-based
- **Storage**: Secure storage (flutter_secure_storage)
- **Refresh**: Automatic token refresh on expiry

### Request Structure
```dart
// Headers
{
  'Content-Type': 'application/json',
  'Authorization': 'Bearer ${accessToken}' // or 'Token ${accessToken}'
}

// Body (example)
{
  "user_id": 123,
  "sports_id": 1,
  "data": { ... }
}
```

### Response Handling
```dart
// Success Response
{
  "status": "success",
  "data": { ... },
  "message": "Operation successful"
}

// Error Response
{
  "status": "error",
  "error": "Error message",
  "code": 400
}
```

## Error Handling

### Strategy
1. **Network Errors**: Retry logic with exponential backoff
2. **API Errors**: Parse error response and show user-friendly messages
3. **Validation Errors**: Client-side validation before API calls
4. **Unexpected Errors**: Log and show generic error message

### Implementation
```dart
try {
  final response = await apiCall();
  return parseResponse(response);
} on NetworkException catch (e) {
  // Handle network errors
  return handleNetworkError(e);
} on ApiException catch (e) {
  // Handle API errors
  return handleApiError(e);
} catch (e) {
  // Handle unexpected errors
  return handleUnexpectedError(e);
}
```

## Security Considerations

### 1. Token Storage
- Use `flutter_secure_storage` for sensitive data
- Never store tokens in plain text
- Clear tokens on logout

### 2. API Communication
- Always use HTTPS
- Validate SSL certificates
- Implement certificate pinning (future enhancement)

### 3. Data Validation
- Validate all user inputs
- Sanitize data before sending to API
- Implement proper type checking

### 4. Code Security
- No hardcoded credentials
- Use environment variables for sensitive config
- Obfuscate code in release builds

## Performance Optimization

### 1. API Optimization
- Implement request caching
- Use pagination for large datasets
- Debounce search requests
- Implement lazy loading

### 2. UI Optimization
- Use `const` constructors where possible
- Implement proper widget keys
- Avoid unnecessary rebuilds
- Use `ListView.builder` for long lists

### 3. Memory Management
- Dispose controllers and streams
- Clear caches periodically
- Optimize image loading

## Testing Strategy

### 1. Unit Tests
- Test all models
- Test service logic
- Test validators and utilities
- Target: >70% coverage

### 2. Integration Tests
- Test API integration
- Test authentication flow
- Test critical user journeys

### 3. Widget Tests
- Test key UI components
- Test user interactions
- Test error states

## Future Enhancements

### Phase 2+
- [ ] Implement offline support
- [ ] Add real-time updates (WebSockets)
- [ ] Implement push notifications
- [ ] Add analytics and crash reporting
- [ ] Implement CI/CD pipeline
- [ ] Add automated testing
- [ ] Implement feature flags
- [ ] Add A/B testing capability

## Dependencies

### Core Dependencies
- `flutter`: SDK
- `http`: HTTP client
- `provider`: State management (to be confirmed)
- `flutter_secure_storage`: Secure storage
- `shared_preferences`: Local preferences

### Development Dependencies
- `flutter_test`: Testing framework
- `mockito`: Mocking for tests
- `flutter_lints`: Linting rules

## Conventions

### Naming Conventions
- **Files**: snake_case (e.g., `customer_service.dart`)
- **Classes**: PascalCase (e.g., `CustomerService`)
- **Variables**: camelCase (e.g., `customerId`)
- **Constants**: SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)

### Code Style
- Follow official Dart style guide
- Use meaningful variable names
- Add comments for complex logic
- Keep functions small and focused
- Maximum line length: 80 characters

### Git Conventions
- **Branches**: feature/*, bugfix/*, hotfix/*
- **Commits**: Conventional commits format
  - feat: New feature
  - fix: Bug fix
  - docs: Documentation
  - refactor: Code refactoring
  - test: Tests

## Documentation Standards

### Code Documentation
- Add dartdoc comments for all public APIs
- Include usage examples
- Document parameters and return values
- Add `@deprecated` tags when applicable

### API Documentation
- Document all endpoints
- Include request/response examples
- Document error codes
- Keep documentation up-to-date

---

**Document Version**: 1.0  
**Last Updated**: December 29, 2025  
**Author**: Anurag Mishra  
**Status**: Living Document (will be updated as architecture evolves)
