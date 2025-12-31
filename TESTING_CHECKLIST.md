# Customer API Integration - Testing Checklist

## ✅ Pre-Testing Setup

- [ ] Ensure you have valid credentials for the Django backend
- [ ] Verify the backend is running at: `https://django-backend-wocs.onrender.com/`
- [ ] Confirm your user account has at least one business associated
- [ ] Flutter project dependencies are installed (`flutter pub get`)

## 🧪 Testing Steps

### Step 1: Test Login API
- [ ] Open the test page: `customer_integration_test.dart`
- [ ] Enter your username
- [ ] Enter your password
- [ ] Click "Test Login"
- [ ] Verify you see: "✅ Login successful!"
- [ ] Check that user information is displayed

**Expected Result:**
```
✅ Login successful!
User: your_username
```

### Step 2: Verify Business Fetch
- [ ] After login, check for business information section
- [ ] Verify business name is displayed
- [ ] Verify business ID is shown

**Expected Result:**
```
Business Information
Business: Your Business Name
ID: business-uuid-here
```

### Step 3: Test Customer Creation
- [ ] Fill in customer name (e.g., "John Doe")
- [ ] Fill in email (e.g., "john@example.com")
- [ ] Fill in phone (e.g., "+1234567890")
- [ ] Fill in address (e.g., "123 Main St")
- [ ] Click "Create Customer"
- [ ] Wait for response

**Expected Result:**
```
✅ Customer created successfully!

Response:
{id: customer-uuid, first_name: John, last_name: Doe, ...}
```

### Step 4: Verify in Backend
- [ ] Log into Django admin panel
- [ ] Navigate to CRM → Customers
- [ ] Find the newly created customer
- [ ] Verify all fields match what you entered

## 🔍 Console Logs to Check

### During Login:
```
=== LOGIN DEBUG ===
Status Code: 200
Response Body: {"access":"...","refresh":"...","user":{...}}
==================
```

### During Business Fetch:
```
Fetched 1 business(es). Using first business: Your Business Name
```

### During Customer Creation:
```
=== ADD CUSTOMER DEBUG ===
Business ID: business-uuid-here
Status Code: 201
Response Body: {"id":"customer-uuid",...}
========================
```

## ❌ Common Issues & Solutions

### Issue 1: "Login failed: Invalid credentials"
**Solution:**
- [ ] Double-check username and password
- [ ] Verify account exists in Django backend
- [ ] Try logging in via Django admin to confirm credentials

### Issue 2: "No businesses found"
**Solution:**
- [ ] Log into Django admin
- [ ] Create a business for your user account
- [ ] Try logging in again

### Issue 3: "Business ID not found"
**Solution:**
- [ ] Ensure you logged in successfully first
- [ ] Check console logs for business fetch errors
- [ ] Try refreshing/restarting the app

### Issue 4: "Failed to create customer"
**Solution:**
- [ ] Check console logs for detailed error
- [ ] Verify all required fields are filled
- [ ] Ensure business ID is valid
- [ ] Check if access token is still valid (try logging in again)

### Issue 5: 401 Unauthorized Error
**Solution:**
- [ ] Token might be expired
- [ ] Log out and log in again
- [ ] Check if token is being sent in headers (see console logs)

## 📊 Test Results Template

Copy this and fill in your results:

```
=== CUSTOMER API INTEGRATION TEST RESULTS ===

Date: _______________
Tester: _______________

Test 1: Login
- Status: [ ] PASS  [ ] FAIL
- Notes: _________________________________

Test 2: Business Fetch
- Status: [ ] PASS  [ ] FAIL
- Business Name: _________________________________
- Business ID: _________________________________

Test 3: Customer Creation
- Status: [ ] PASS  [ ] FAIL
- Customer ID: _________________________________
- Notes: _________________________________

Test 4: Backend Verification
- Status: [ ] PASS  [ ] FAIL
- Customer found in backend: [ ] YES  [ ] NO

Overall Result: [ ] ALL TESTS PASSED  [ ] SOME FAILED

Issues Encountered:
_________________________________
_________________________________

===========================================
```

## 🚀 Next Steps After Testing

Once all tests pass:

- [ ] Update the existing `Add_customer.dart` page to use new API
- [ ] Test customer creation from the actual app UI
- [ ] Implement customer listing with new API
- [ ] Add error handling for production
- [ ] Implement token refresh mechanism
- [ ] Add loading states and better UX
- [ ] Test edge cases (empty fields, invalid data, etc.)
- [ ] Deploy to production

## 📝 Notes

- All API calls are logged to console for debugging
- Check console logs if anything fails
- The test page shows real-time status updates
- You can run tests multiple times safely

## 🆘 Need Help?

If tests fail:
1. Check console logs for detailed errors
2. Review `CUSTOMER_API_INTEGRATION.md` for troubleshooting
3. Verify backend API is working (use curl or Postman)
4. Check `CODE_SNIPPETS.dart` for example implementations

---

**Good luck with testing! 🎉**
