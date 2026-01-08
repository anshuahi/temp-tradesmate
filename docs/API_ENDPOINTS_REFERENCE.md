# TradesMate API Endpoints Summary

**Backend URL:** https://django-backend-wocs.onrender.com/api/  
**Documentation:** https://django-backend-wocs.onrender.com/api/docs/  
**Last Updated:** January 2, 2026

---

## Authentication

All endpoints require JWT Bearer token authentication:
```
Authorization: Bearer <your_jwt_token>
```

### Token Management
- `POST /api/users/token/` - Login and get access token
- `POST /api/users/token/refresh/` - Refresh access token

---

## 1. Businesses API

### Business CRUD
- `GET /api/businesses/` - List all businesses for current user
- `POST /api/businesses/` - Create a new business
- `GET /api/businesses/{id}/` - Get business details
- `PUT /api/businesses/{id}/` - Update business (full update)
- `PATCH /api/businesses/{id}/` - Partially update business
- `DELETE /api/businesses/{id}/` - Soft delete business

### Business Settings
- `GET /api/businesses/{id}/settings/` - Get business settings
- `PUT /api/businesses/{id}/settings/` - Update business settings
- `PATCH /api/businesses/{id}/settings/` - Partially update settings

---

## 2. Business Members (Team Management) API

**Base Path:** `/api/businesses/{id}/members/`

### Team Member Management
- **`GET /api/businesses/{id}/members/`**  
  List all members of a business  
  **Access:** Any business member  
  **Returns:** Array of team members with roles
  
- **`POST /api/businesses/{id}/members/add/`**  
  Invite or add a new member to the business  
  **Access:** Admin or Owner only  
  **Request Body:**
  ```json
  {
    "email": "user@example.com",
    "role": "member"  // viewer, member, admin, owner
  }
  ```
  
- **`PATCH /api/businesses/{id}/members/{membership_id}/role/`**  
  Update a team member's role  
  **Access:** Admin or Owner only  
  **Request Body:**
  ```json
  {
    "role": "admin"  // viewer, member, admin, owner
  }
  ```
  
- **`DELETE /api/businesses/{id}/members/{membership_id}/remove/`**  
  Remove a member from the business  
  **Access:** Admin or Owner only  
  **Note:** Cannot remove the owner

### Member Roles
- **viewer** - Read-only access to all data
- **member** - Can manage jobs, customers, invoices
- **admin** - Can manage members, settings, full job/CRM access
- **owner** - Full access, can delete business, manage all members

---

## 3. User Profile API

**Base Path:** `/api/users/`

### User Profile Management
- **`GET /api/users/me/`**  
  Get current authenticated user details  
  **Returns:** Basic user info (id, email, name)
  
- **`GET /api/users/profile/`**  
  Get full user profile  
  **Returns:** Complete profile with all fields
  
- **`PUT /api/users/profile/`**  
  Update user profile (full update)  
  **Request Body:**
  ```json
  {
    "first_name": "John",
    "last_name": "Doe",
    "phone": "555-123-4567",
    "avatar_url": "https://...",
    "timezone": "America/Denver"
  }
  ```
  
- **`PATCH /api/users/profile/`**  
  Partially update user profile  
  **Request Body:** Same as PUT, but all fields optional

### User Settings
- **`POST /api/users/notification-preferences/`**  
  Update notification settings  
  **Request Body:**
  ```json
  {
    "email_notifications": true,
    "push_notifications": true,
    "sms_notifications": false
  }
  ```
  
- **`POST /api/users/verify-phone/`**  
  Verify phone number  
  **Request Body:**
  ```json
  {
    "phone": "555-123-4567",
    "verification_code": "123456"
  }
  ```

---

## 4. Jobs API

**Base Path:** `/api/{business_id}/jobs/`

### Job CRUD
- `GET /api/{business_id}/jobs/` - List all jobs with filtering
- `POST /api/{business_id}/jobs/` - Create a new job
- `GET /api/{business_id}/jobs/{id}/` - Get job details
- `PUT /api/{business_id}/jobs/{id}/` - Update job
- `PATCH /api/{business_id}/jobs/{id}/` - Partially update job
- `DELETE /api/{business_id}/jobs/{id}/` - Soft delete job

### Job Management
- `POST /api/{business_id}/jobs/{id}/schedule/` - Schedule a job
- `POST /api/{business_id}/jobs/{id}/start/` - Start a job
- `POST /api/{business_id}/jobs/{id}/complete/` - Mark job as completed
- `POST /api/{business_id}/jobs/{id}/cancel/` - Cancel a job
- `POST /api/{business_id}/jobs/{id}/assign-technician/` - Assign technician

### Job Analytics
- `GET /api/{business_id}/jobs/dashboard/` - Get job dashboard metrics
- `GET /api/{business_id}/jobs/overdue/` - Get overdue jobs
- `GET /api/{business_id}/jobs/scheduled/` - Get scheduled jobs

### Job Filters
- `status`: pending, scheduled, en_route, in_progress, completed, invoiced, cancelled
- `priority`: urgent, high, normal, low
- `customer`: Filter by customer UUID
- `is_overdue`: true/false
- `date_from`, `date_to`: ISO date range
- `search`: Search in job number, title, description

---

## 5. Customers (CRM) API

**Base Path:** `/api/crm/{business_id}/customers/`

### Customer CRUD
- `GET /api/crm/{business_id}/customers/` - List customers with filtering
- `POST /api/crm/{business_id}/customers/` - Create a new customer
- `GET /api/crm/{business_id}/customers/{id}/` - Get customer details
- `PUT /api/crm/{business_id}/customers/{id}/` - Update customer
- `PATCH /api/crm/{business_id}/customers/{id}/update/` - Partial update
- `DELETE /api/crm/{business_id}/customers/{id}/delete/` - Soft delete customer

### Customer Management
- `POST /api/crm/{business_id}/customers/{id}/restore/` - Restore deleted customer
- `GET /api/crm/{business_id}/customers/stats/` - Get customer statistics

### Customer Addresses
- `GET /api/crm/{business_id}/addresses/` - List all addresses
- `POST /api/crm/{business_id}/addresses/create/` - Create address
- `GET /api/crm/{business_id}/addresses/{id}/` - Get address details
- `PATCH /api/crm/{business_id}/addresses/{id}/update/` - Update address
- `DELETE /api/crm/{business_id}/addresses/{id}/delete/` - Delete address

### Customer Tags
- `GET /api/crm/{business_id}/tags/` - List all tags
- `POST /api/crm/{business_id}/tags/create/` - Create a tag
- `GET /api/crm/{business_id}/tags/{id}/` - Get tag details
- `DELETE /api/crm/{business_id}/tags/{id}/delete/` - Delete tag

---

## 6. Invoices API

**Base Path:** `/api/{business_id}/invoices/`

### Invoice CRUD
- `GET /api/{business_id}/invoices/` - List invoices
- `POST /api/{business_id}/invoices/` - Create invoice
- `GET /api/{business_id}/invoices/{id}/` - Get invoice details
- `PUT /api/{business_id}/invoices/{id}/` - Update invoice
- `PATCH /api/{business_id}/invoices/{id}/` - Partial update
- `DELETE /api/{business_id}/invoices/{id}/` - Delete invoice

### Invoice Management
- `POST /api/{business_id}/invoices/{id}/send/` - Send invoice to customer
- `POST /api/{business_id}/invoices/{id}/mark-paid/` - Mark as paid
- `GET /api/{business_id}/invoices/{id}/pdf/` - Download PDF

---

## 7. Estimates API

**Base Path:** `/api/{business_id}/estimates/`

### Estimate CRUD
- `GET /api/{business_id}/estimates/` - List estimates
- `POST /api/{business_id}/estimates/` - Create estimate
- `GET /api/{business_id}/estimates/{id}/` - Get estimate details
- `PUT /api/{business_id}/estimates/{id}/` - Update estimate
- `DELETE /api/{business_id}/estimates/{id}/` - Delete estimate

### Estimate Management
- `POST /api/{business_id}/estimates/{id}/send/` - Send to customer
- `POST /api/{business_id}/estimates/{id}/approve/` - Mark as approved
- `POST /api/{business_id}/estimates/{id}/convert-to-job/` - Convert to job

---

## Common Parameters

### Pagination
- `page`: Page number (default: 1)
- `page_size`: Items per page (default: 20, max: 100)

### Ordering
- `ordering`: Field to sort by (prefix with `-` for descending)
- Examples: `created_at`, `-created_at`, `name`, `-name`

### Search
- `search`: Search term to filter results

---

## Error Responses

### 400 Bad Request
```json
{
  "error": "Invalid input data",
  "details": { "field_name": ["Error message"] }
}
```

### 401 Unauthorized
```json
{
  "error": "Authentication required"
}
```

### 403 Forbidden
```json
{
  "error": "You do not have permission to perform this action"
}
```

### 404 Not Found
```json
{
  "error": "Resource not found"
}
```

### 500 Internal Server Error
```json
{
  "error": "Internal server error occurred"
}
```

---

## Phase 2 Relevant Endpoints

For Phase 2 implementation, focus on these:

### Primary Endpoints
1. `GET /api/businesses/` - List user's businesses
2. `GET /api/businesses/{id}/` - Get business details
3. `PUT /api/businesses/{id}/` - Update business
4. `GET /api/businesses/{id}/settings/` - Get settings
5. `PUT /api/businesses/{id}/settings/` - Update settings
6. `GET /api/businesses/{id}/members/` - List team members (to get current user's role)

### Secondary Endpoints (Phase 3+)
- User profile management
- Team member management (add, remove, change roles)
- Jobs, Customers, Invoices, Estimates

---

## Notes for Implementation

1. **Business Context Required:** Most endpoints require `{business_id}` in the path
2. **Role-Based Access:** Check user's role before showing edit/delete options
3. **Soft Deletes:** Deleted resources can be restored (except hard deletes)
4. **UUID Keys:** All IDs are UUIDs, not integers
5. **Timestamps:** All dates in ISO 8601 format
6. **Pagination:** Results are paginated by default

---

## Next Steps for Phase 2

Now that we have the API documentation:

1. ✅ **Day 1 Complete** - Models created
2. **Day 2 (Next)** - Create `BusinessService` to call these endpoints:
   - `GET /api/businesses/`
   - `GET /api/businesses/{id}/`
   - `PUT /api/businesses/{id}/`
   - `GET /api/businesses/{id}/settings/`
   - `PUT /api/businesses/{id}/settings/`
   - `GET /api/businesses/{id}/members/` (to get current user's role)

---

**Ready to proceed with Day 2!** 🚀
