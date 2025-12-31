# TradesMate API Documentation

**Version**: 1.0  
**Last Updated**: December 29, 2025  
**Base URL**: TBD (to be configured in `api_config.dart`)

---

## Table of Contents
1. [Authentication](#authentication)
2. [Business APIs](#business-apis)
3. [Customer APIs](#customer-apis)
4. [Job APIs](#job-apis)
5. [Technician APIs](#technician-apis)
6. [Error Handling](#error-handling)
7. [Common Patterns](#common-patterns)

---

## Authentication

### Overview
The API uses token-based authentication. All authenticated requests must include an authorization header.

### Authentication Types
- **Bearer Token**: `Authorization: Bearer {access_token}`
- **Token**: `Authorization: Token {access_token}`

### Endpoints

#### 1. Login
**Endpoint**: `POST /auth/login`

**Description**: Authenticate user and receive access tokens.

**Request**:
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 123,
      "email": "user@example.com",
      "name": "John Doe",
      "role": "admin"
    }
  },
  "message": "Login successful"
}
```

**Response** (Error - 401):
```json
{
  "status": "error",
  "error": "Invalid credentials",
  "code": 401
}
```

**Flutter Implementation**:
```dart
Future<LoginResponse> login(String email, String password) async {
  final response = await http.post(
    Uri.parse('${ApiConfig.baseUrl}/auth/login'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'password': password,
    }),
  );
  
  if (response.statusCode == 200) {
    return LoginResponse.fromJson(jsonDecode(response.body));
  } else {
    throw ApiException.fromResponse(response);
  }
}
```

---

#### 2. Signup
**Endpoint**: `POST /auth/signup`

**Description**: Register a new user.

**Request**:
```json
{
  "email": "user@example.com",
  "password": "password123",
  "name": "John Doe",
  "phone": "+1234567890"
}
```

**Response** (Success - 201):
```json
{
  "status": "success",
  "data": {
    "user_id": 123,
    "email": "user@example.com",
    "verification_required": true
  },
  "message": "User created successfully"
}
```

---

#### 3. OTP Verification
**Endpoint**: `POST /auth/verify-otp`

**Description**: Verify OTP sent to user's phone/email.

**Request**:
```json
{
  "user_id": 123,
  "otp": "123456"
}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "verified": true,
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  },
  "message": "OTP verified successfully"
}
```

---

#### 4. Refresh Token
**Endpoint**: `POST /auth/refresh`

**Description**: Refresh access token using refresh token.

**Request**:
```json
{
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

---

#### 5. Logout
**Endpoint**: `POST /auth/logout`

**Description**: Invalidate current session.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "message": "Logged out successfully"
}
```

---

## Business APIs

### 1. Get All Businesses
**Endpoint**: `GET /businesses`

**Description**: Retrieve all businesses for the authenticated user.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Query Parameters**:
- `page` (optional): Page number (default: 1)
- `limit` (optional): Items per page (default: 20)
- `search` (optional): Search term

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "businesses": [
      {
        "id": 1,
        "name": "ABC Plumbing",
        "address": "123 Main St",
        "phone": "+1234567890",
        "email": "contact@abcplumbing.com",
        "created_at": "2025-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "current_page": 1,
      "total_pages": 5,
      "total_items": 100
    }
  }
}
```

---

### 2. Get Business Details
**Endpoint**: `GET /businesses/{id}`

**Description**: Get details of a specific business.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name": "ABC Plumbing",
    "address": "123 Main St",
    "phone": "+1234567890",
    "email": "contact@abcplumbing.com",
    "website": "https://abcplumbing.com",
    "created_at": "2025-01-01T00:00:00Z",
    "updated_at": "2025-01-15T00:00:00Z"
  }
}
```

---

### 3. Create Business
**Endpoint**: `POST /businesses`

**Description**: Create a new business.

**Headers**:
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request**:
```json
{
  "name": "ABC Plumbing",
  "address": "123 Main St",
  "phone": "+1234567890",
  "email": "contact@abcplumbing.com",
  "website": "https://abcplumbing.com"
}
```

**Response** (Success - 201):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name": "ABC Plumbing",
    "created_at": "2025-01-01T00:00:00Z"
  },
  "message": "Business created successfully"
}
```

---

### 4. Update Business
**Endpoint**: `PUT /businesses/{id}`

**Description**: Update an existing business.

**Headers**:
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request**:
```json
{
  "name": "ABC Plumbing Services",
  "phone": "+1234567891"
}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name": "ABC Plumbing Services",
    "updated_at": "2025-01-15T00:00:00Z"
  },
  "message": "Business updated successfully"
}
```

---

### 5. Delete Business
**Endpoint**: `DELETE /businesses/{id}`

**Description**: Delete a business.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "message": "Business deleted successfully"
}
```

---

## Customer APIs

### 1. Get All Customers
**Endpoint**: `GET /customers`

**Description**: Retrieve all customers.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Query Parameters**:
- `page` (optional): Page number
- `limit` (optional): Items per page
- `search` (optional): Search term
- `business_id` (optional): Filter by business

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "customers": [
      {
        "id": 1,
        "name": "John Doe",
        "email": "john@example.com",
        "phone": "+1234567890",
        "address": "456 Oak St",
        "business_id": 1,
        "created_at": "2025-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "current_page": 1,
      "total_pages": 10,
      "total_items": 200
    }
  }
}
```

---

### 2. Create Customer
**Endpoint**: `POST /customers`

**Description**: Create a new customer.

**Headers**:
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request**:
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+1234567890",
  "address": "456 Oak St",
  "business_id": 1
}
```

**Response** (Success - 201):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name": "John Doe",
    "created_at": "2025-01-01T00:00:00Z"
  },
  "message": "Customer created successfully"
}
```

---

## Job APIs

### 1. Get All Jobs
**Endpoint**: `GET /jobs`

**Description**: Retrieve all jobs.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Query Parameters**:
- `page` (optional): Page number
- `limit` (optional): Items per page
- `status` (optional): Filter by status (pending, in_progress, completed, cancelled)
- `customer_id` (optional): Filter by customer
- `technician_id` (optional): Filter by technician

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "jobs": [
      {
        "id": 1,
        "title": "Fix Leaking Pipe",
        "description": "Kitchen sink pipe is leaking",
        "status": "pending",
        "customer_id": 1,
        "technician_id": 2,
        "scheduled_date": "2025-01-20T10:00:00Z",
        "created_at": "2025-01-15T00:00:00Z"
      }
    ],
    "pagination": {
      "current_page": 1,
      "total_pages": 15,
      "total_items": 300
    }
  }
}
```

---

### 2. Create Job
**Endpoint**: `POST /jobs`

**Description**: Create a new job.

**Headers**:
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request**:
```json
{
  "title": "Fix Leaking Pipe",
  "description": "Kitchen sink pipe is leaking",
  "customer_id": 1,
  "technician_id": 2,
  "scheduled_date": "2025-01-20T10:00:00Z",
  "priority": "high"
}
```

**Response** (Success - 201):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "title": "Fix Leaking Pipe",
    "status": "pending",
    "created_at": "2025-01-15T00:00:00Z"
  },
  "message": "Job created successfully"
}
```

---

### 3. Update Job Status
**Endpoint**: `PATCH /jobs/{id}/status`

**Description**: Update job status.

**Headers**:
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request**:
```json
{
  "status": "in_progress",
  "notes": "Started working on the job"
}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "status": "in_progress",
    "updated_at": "2025-01-20T10:30:00Z"
  },
  "message": "Job status updated successfully"
}
```

---

## Technician APIs

### 1. Get All Technicians
**Endpoint**: `GET /technicians`

**Description**: Retrieve all technicians.

**Headers**:
```
Authorization: Bearer {access_token}
```

**Response** (Success - 200):
```json
{
  "status": "success",
  "data": {
    "technicians": [
      {
        "id": 1,
        "name": "Mike Smith",
        "email": "mike@example.com",
        "phone": "+1234567890",
        "specialization": "Plumbing",
        "status": "available",
        "created_at": "2025-01-01T00:00:00Z"
      }
    ]
  }
}
```

---

## Error Handling

### Error Response Format
```json
{
  "status": "error",
  "error": "Error message",
  "code": 400,
  "details": {
    "field": "email",
    "message": "Email is required"
  }
}
```

### HTTP Status Codes
- `200` - Success
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `422` - Validation Error
- `500` - Internal Server Error

### Common Error Codes
| Code | Message | Description |
|------|---------|-------------|
| 1001 | Invalid credentials | Login failed |
| 1002 | Token expired | Access token has expired |
| 1003 | Invalid token | Token is malformed or invalid |
| 2001 | Resource not found | Requested resource doesn't exist |
| 2002 | Validation failed | Input validation error |
| 3001 | Permission denied | User lacks required permissions |

---

## Common Patterns

### Pagination
All list endpoints support pagination:
```
GET /endpoint?page=1&limit=20
```

### Searching
All list endpoints support search:
```
GET /endpoint?search=query
```

### Filtering
Endpoints support various filters:
```
GET /jobs?status=pending&customer_id=1
```

### Sorting
Endpoints support sorting:
```
GET /endpoint?sort=created_at&order=desc
```

---

## Rate Limiting
- **Rate**: 100 requests per minute per user
- **Header**: `X-RateLimit-Remaining`
- **Response** (429):
```json
{
  "status": "error",
  "error": "Rate limit exceeded",
  "code": 429,
  "retry_after": 60
}
```

---

## Versioning
API version is included in the base URL:
```
https://api.example.com/v1/
```

---

**Notes**:
- All timestamps are in ISO 8601 format (UTC)
- All requests must use HTTPS
- Request/response bodies use JSON format
- Authentication tokens expire after 24 hours
- Refresh tokens expire after 30 days

---

**Last Updated**: December 29, 2025  
**Maintained By**: Anurag Mishra
