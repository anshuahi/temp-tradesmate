# 🎯 Customer API Integration - Quick Start Guide

## 📦 What's Included

This integration package includes everything you need to connect your TradesMate Flutter app with the Django backend customer creation API.

### 📁 Files Overview

| File | Purpose |
|------|---------|
| `INTEGRATION_SUMMARY.md` | Overview of all changes and what was done |
| `CUSTOMER_API_INTEGRATION.md` | Detailed API documentation and integration guide |
| `TESTING_CHECKLIST.md` | Step-by-step testing instructions |
| `CODE_SNIPPETS.dart` | Ready-to-use code snippets and helper functions |
| `customer_api_flow.png` | Visual flowchart of the integration |

### 🆕 New Files Created

1. **Models:**
   - `lib/com/tradesmate/app/models/business.dart` - Business model

2. **API Services:**
   - `lib/com/tradesmate/app/api-integration/get-business-details.dart` - Business API

3. **Pages:**
   - `lib/com/tradesmate/app/pages/customer_integration_test.dart` - Test page

### ✏️ Modified Files

1. `lib/com/tradesmate/app/service/user_service.dart` - Added business ID support
2. `lib/com/tradesmate/app/api-integration/get-customer-details.dart` - Updated for new API

## 🚀 Quick Start (3 Steps)

### Step 1: Review the Integration
```bash
# Read the summary
open INTEGRATION_SUMMARY.md

# Check the API documentation
open CUSTOMER_API_INTEGRATION.md
```

### Step 2: Run the Test Page
```dart
// Add this to your app's navigation
import 'package:your_app/com/tradesmate/app/pages/customer_integration_test.dart';

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => CustomerIntegrationTestPage(),
  ),
);
```

### Step 3: Test the Flow
1. Enter your Django backend credentials
2. Click "Test Login"
3. Fill in customer details
4. Click "Create Customer"
5. Verify success message

## 📖 Documentation Structure

### For Quick Reference:
→ **Start here:** `INTEGRATION_SUMMARY.md`

### For API Details:
→ **Read:** `CUSTOMER_API_INTEGRATION.md`

### For Testing:
→ **Follow:** `TESTING_CHECKLIST.md`

### For Code Examples:
→ **Use:** `CODE_SNIPPETS.dart`

### For Visual Understanding:
→ **View:** `customer_api_flow.png`

## 🔑 Key Concepts

### The Flow
```
1. Login → Get access token
2. Fetch Businesses → Get business_id
3. Create Customer → Use business_id in API call
```

### Required Data
- **Login:** username, password
- **Business:** Automatically fetched after login
- **Customer:** name, email, phone, address, notes

### Authentication
All API calls (except login) require:
```
Authorization: Bearer {access_token}
```

## 💡 Usage Examples

### Complete Flow
```dart
// 1. Login
final response = await login('username', 'password');
await UserService().setAuthResponse(response);

// 2. Businesses are fetched automatically in fetchInitialData()
// Or manually:
final businesses = await getAllBusinesses();

// 3. Create customer
final customer = Customer(
  name: 'John Doe',
  email: 'john@example.com',
  phone: '+1234567890',
  address: '123 Main St',
  notes: 'VIP customer',
  agentId: UserService().agentId,
);

final result = await addCustomer(customer);
```

See `CODE_SNIPPETS.dart` for more examples!

## ✅ Testing Checklist

- [ ] Read `INTEGRATION_SUMMARY.md`
- [ ] Review `CUSTOMER_API_INTEGRATION.md`
- [ ] Run the test page
- [ ] Follow `TESTING_CHECKLIST.md`
- [ ] Verify customer in Django backend
- [ ] Update existing Add Customer page
- [ ] Test in production

## 🐛 Troubleshooting

### Quick Fixes

**Problem:** Login fails
- Check credentials in Django admin
- Verify backend URL is correct

**Problem:** No businesses found
- Create a business in Django admin for your user
- Refresh and try again

**Problem:** Customer creation fails
- Check console logs for detailed error
- Verify business_id exists
- Ensure all required fields are filled

**Problem:** 401 Unauthorized
- Token expired - log in again
- Check if token is in request headers

### Detailed Troubleshooting
See `CUSTOMER_API_INTEGRATION.md` → Troubleshooting section

## 📞 API Endpoints Reference

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/users/login/` | POST | User login |
| `/api/businesses/` | GET | Get user's businesses |
| `/api/crm/{business_id}/customers/create/` | POST | Create customer |

## 🎯 Next Steps

1. **Test the integration** using the test page
2. **Update existing pages** to use the new API
3. **Implement customer listing** with new endpoint
4. **Add error handling** for production
5. **Implement token refresh** mechanism

## 📚 Additional Resources

- **Django Backend API Docs:** https://django-backend-wocs.onrender.com/api/docs/
- **Test Page:** `lib/com/tradesmate/app/pages/customer_integration_test.dart`
- **Code Examples:** `CODE_SNIPPETS.dart`

## 🎉 You're All Set!

Everything is ready to test. Follow the testing checklist and you'll have customer creation working in no time!

### Need Help?
1. Check console logs for errors
2. Review the documentation files
3. Use the code snippets as reference
4. Test with the provided test page

---

**Happy Coding! 🚀**

*Last Updated: December 27, 2024*
