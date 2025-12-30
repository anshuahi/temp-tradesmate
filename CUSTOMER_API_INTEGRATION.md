# Customer API Integration Guide

## Overview
This guide explains how to integrate the Django backend customer creation API with the TradesMate Flutter app.

## API Endpoints

### 1. Login API
**Endpoint:** `POST /api/users/login/`

**Request Body:**
```json
{
  "username": "your_username",
  "password": "your_password"
}
```

**Response (200 OK):**
```json
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": "uuid-here",
    "username": "testuser",
    "email": "test@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "full_name": "John Doe",
    "phone": "+1234567890",
    "is_active": true,
    ...
  }
}
```

### 2. Get Businesses API
**Endpoint:** `GET /api/businesses/`

**Headers:**
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Response (200 OK):**
```json
[
  {
    "id": "business-uuid",
    "name": "My Business",
    "description": "Business description",
    "owner_id": "user-uuid",
    "created_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-01T00:00:00Z"
  }
]
```

### 3. Create Customer API
**Endpoint:** `POST /api/crm/{business_id}/customers/create/`

**Headers:**
```
Authorization: Bearer {access_token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "first_name": "Jane",
  "last_name": "Smith",
  "email": "jane.smith@example.com",
  "phone": "+1234567890",
  "address": "123 Main St, City, State 12345",
  "notes": "Important customer"
}
```

**Response (201 Created):**
```json
{
  "id": "customer-uuid",
  "first_name": "Jane",
  "last_name": "Smith",
  "email": "jane.smith@example.com",
  "phone": "+1234567890",
  "address": "123 Main St, City, State 12345",
  "notes": "Important customer",
  "business_id": "business-uuid",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z"
}
```

## Integration Flow

### Step 1: User Login
```dart
import '../LOGIN/login-api.dart';
import '../service/user_service.dart';

// Login
final response = await login(username, password);

if (response != null && response.containsKey('access')) {
  // Save tokens and user data
  await UserService().setAuthResponse(response);
  
  print('Logged in as: ${UserService().getUser?.username}');
  print('Access Token: ${UserService().accessToken}');
}
```

### Step 2: Fetch Businesses
```dart
import '../api-integration/get-business-details.dart';

// Fetch businesses
final businesses = await getAllBusinesses();

if (businesses.isNotEmpty) {
  print('Business ID: ${UserService().businessId}');
  print('Business Name: ${businesses.first.name}');
}
```

### Step 3: Create Customer
```dart
import '../api-integration/get-customer-details.dart';
import '../models/customer.dart';

// Create customer
final customer = Customer(
  name: 'Jane Smith',  // Will be split into first_name and last_name
  email: 'jane.smith@example.com',
  phone: '+1234567890',
  address: '123 Main St, City, State 12345',
  notes: 'Important customer',
  agentId: UserService().agentId,
);

final response = await addCustomer(customer);

if (response != null) {
  print('Customer created successfully!');
  print('Customer ID: ${response['id']}');
}
```

## Testing the Integration

### Using the Test Page

1. **Navigate to the test page:**
   ```dart
   Navigator.push(
     context,
     MaterialPageRoute(
       builder: (context) => CustomerIntegrationTestPage(),
     ),
   );
   ```

2. **Test the flow:**
   - Enter your username and password
   - Click "Test Login"
   - Wait for business information to load
   - Fill in customer details
   - Click "Create Customer"
   - Check the status message for results

### Manual Testing Steps

1. **Test Login:**
   ```bash
   curl -X POST https://django-backend-wocs.onrender.com/api/users/login/ \
     -H "Content-Type: application/json" \
     -d '{"username":"your_username","password":"your_password"}'
   ```

2. **Test Get Businesses:**
   ```bash
   curl -X GET https://django-backend-wocs.onrender.com/api/businesses/ \
     -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
   ```

3. **Test Create Customer:**
   ```bash
   curl -X POST https://django-backend-wocs.onrender.com/api/crm/BUSINESS_ID/customers/create/ \
     -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
       "first_name": "Jane",
       "last_name": "Smith",
       "email": "jane.smith@example.com",
       "phone": "+1234567890",
       "address": "123 Main St",
       "notes": "Test customer"
     }'
   ```

## Files Modified/Created

### New Files:
1. `lib/com/tradesmate/app/models/business.dart` - Business model
2. `lib/com/tradesmate/app/api-integration/get-business-details.dart` - Business API
3. `lib/com/tradesmate/app/pages/customer_integration_test.dart` - Test page

### Modified Files:
1. `lib/com/tradesmate/app/service/user_service.dart`
   - Added `businessId` field
   - Added `setBusinessId()` method
   - Updated `fetchInitialData()` to fetch businesses
   - Added import for business API

2. `lib/com/tradesmate/app/api-integration/get-customer-details.dart`
   - Updated `addCustomer()` to use new Django API endpoint
   - Added authentication headers
   - Changed request body format to match Django API

## Important Notes

1. **Business ID Requirement:**
   - The customer creation API requires a `business_id` in the URL
   - This is automatically fetched and stored after login
   - Make sure the user has at least one business associated with their account

2. **Authentication:**
   - All API calls (except login) require the `Authorization: Bearer {token}` header
   - Tokens are automatically stored in `UserService` after login

3. **Name Handling:**
   - The Flutter `Customer` model uses a single `name` field
   - This is automatically split into `first_name` and `last_name` for the API
   - Format: "FirstName LastName" → `first_name: "FirstName"`, `last_name: "LastName"`

4. **Error Handling:**
   - Check console logs for detailed error messages
   - The API returns different status codes:
     - 200/201: Success
     - 400: Bad request (validation error)
     - 401: Unauthorized (invalid/expired token)
     - 404: Not found (invalid business_id)

## Troubleshooting

### "Business ID not found" Error
- Make sure you're logged in
- Verify that `getAllBusinesses()` was called after login
- Check if the user has any businesses in the backend

### "Unauthorized" Error
- Token might be expired
- Try logging in again
- Verify the token is being sent in headers

### Customer Creation Fails
- Check that all required fields are filled
- Verify the business_id is valid
- Check console logs for detailed error messages
- Ensure the access token is valid

## Next Steps

1. **Update existing Add Customer page:**
   - The current `Add_customer.dart` page needs to be updated to use the new API
   - Or redirect to the test page for now

2. **Implement customer listing:**
   - Update the customer list API to use the new Django endpoint
   - Endpoint: `GET /api/crm/{business_id}/customers/`

3. **Add error handling:**
   - Show user-friendly error messages
   - Handle token expiration and refresh

4. **Test with real data:**
   - Create a test account on the backend
   - Test the complete flow end-to-end
