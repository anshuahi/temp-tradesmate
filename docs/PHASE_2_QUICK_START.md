# Phase 2 - Quick Start Guide
**Business Module - Production UI**  
**Date:** January 5, 2026

---

## 🚀 What's New

Phase 2 is now **91% complete**! We've added 4 beautiful production-ready screens for managing your business information:

1. **Business Selection Screen** - Switch between multiple businesses
2. **Business Profile Screen** - View complete business details
3. **Edit Business Screen** - Update business information
4. **Business Settings Screen** - Configure tax, numbering, and payment terms

---

## 📍 How to Access

### From Your App
All business screens are accessible via the `business` module:

```dart
import 'package:tradesmate/com/tradesmate/app/pages/business/business.dart';

// Or import individual screens:
import 'package:tradesmate/com/tradesmate/app/pages/business/business_selection_screen.dart';
import 'package:tradesmate/com/tradesmate/app/pages/business/business_profile_screen.dart';
import 'package:tradesmate/com/tradesmate/app/pages/business/edit_business_screen.dart';
import 'package:tradesmate/com/tradesmate/app/pages/business/business_settings_screen.dart';
```

### Navigation Examples

#### Business Selection
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BusinessSelectionScreen(),
  ),
);
```

#### Business Profile
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BusinessProfileScreen(),
  ),
);
```

#### Edit Business
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => EditBusinessScreen(),
  ),
);
```

#### Business Settings
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BusinessSettingsScreen(),
  ),
);
```

---

## 🎯 Usage Guide

### 1. Business Selection Screen

**Purpose:** Allow users to view and switch between businesses

**When to Use:**
- App has multiple businesses
- User wants to change active workspace
- After login (if user has > 1 business)

**Features:**
- ✨ Beautiful gradient UI with animations
- 📋 List of all user's businesses
- 🎯 Highlights active business
- 🔄 Tap to switch businesses
- 📊 Shows trade type and location

**Example:**
```dart
// Show business selection
final provider = Provider.of<BusinessProvider>(context, listen: false);

if (provider.businesses.length > 1) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => BusinessSelectionScreen()),
  );
}
```

---

### 2. Business Profile Screen

**Purpose:** View detailed business information

**When to Use:**
- User wants to see business details
- Navigating from dashboard
- Before editing business

**Features:**
- 🏢 Business information (name, trade type, description)
- 📧 Contact information (email, phone)
- 📍 Full address display
- 👤 Role badge (Owner/Admin/Member/Viewer)
- ✏️ Edit button (admin+ only)
- ⚙️ Settings quick action (admin+ only)

**Role-Based Behavior:**
- **Viewer/Member**: View-only, no edit button
- **Admin/Owner**: Can edit business and settings

**Example:**
```dart
// Navigate to business profile
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BusinessProfileScreen(),
  ),
);
```

---

### 3. Edit Business Screen

**Purpose:** Update business information

**When to Use:**
- Admin/Owner wants to edit business details
- Initial business setup
- Updating contact info or address

**Features:**
- 📝 Comprehensive form with validation
- 🎯 Organized sections (Basic, Contact, Address)
- ✅ Real-time validation
- 🔄 Change tracking (sends only modified fields)
- 💾 Save with loading indicator
- ❌ Email format validation

**Permissions:**
- **Required**: Admin or Owner role
- **Access**: Via FAB on Business Profile Screen

**Form Fields:**
- **Basic**: Display name*, legal name, DBA name, trade type, description
- **Contact**: Email (validated), phone
- **Address**: Line 1, Line 2, City, State, ZIP

\* = Required field

**Example:**
```dart
// Only allow admins/owners
final provider = Provider.of<BusinessProvider>(context, listen: false);

if (provider.canEditBusiness) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => EditBusinessScreen(),
    ),
  );
} else {
  // Show permission denied message
}
```

---

### 4. Business Settings Screen

**Purpose:** Configure business settings (tax, numbering, payments)

**When to Use:**
- Setting up business for first time
- Changing tax rate
- Updating invoice/job numbering
- Modifying payment terms

**Features:**
- 🔢 Tax configuration (rate + label)
- 🏷️ Numbering prefixes (jobs, invoices, estimates)
- 💰 Payment terms (0-60 days)
- 🔒 Edit mode toggle
- ✅ Validation (tax rate 0-100%)
- 👁️ Next number preview

**Permissions:**
- **View**: All users
- **Edit**: Admin or Owner only

**Settings Sections:**
1. **Tax Configuration**
   - Tax rate (0-100%)
   - Tax label (e.g., "Sales Tax")

2. **Numbering Configuration**
   - Job number prefix (e.g., "JOB-")
   - Invoice number prefix (e.g., "INV-")
   - Estimate number prefix (e.g., "EST-")
   - Preview of next numbers

3. **Payment Terms**
   - Due on Receipt (0 days)
   - Net 15/30/45/60 days

**Example:**
```dart
// Navigate to settings
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BusinessSettingsScreen(),
  ),
);
```

---

## 🎨 UI Features

### Beautiful Gradient Design
All screens feature:
- Purple-to-pink gradients (#3A0CA3 → #7209B7 → #B5179E)
- Smooth animations
- Modern card layouts
- Consistent spacing
- Professional shadows

### Role-Based UI
The UI automatically adapts based on user role:
- **Viewer**: Read-only, no edit buttons
- **Member**: Read-only, settings visible
- **Admin**: Full edit access
- **Owner**: Full access to everything

### Loading States
- Circular progress indicators
- Disabled buttons during save
- Smooth transitions

### Error Handling
- User-friendly error messages
- Retry buttons for network errors
- Validation feedback
- Snackbar notifications

---

## 🔐 Permissions Reference

| Action | Viewer | Member | Admin | Owner |
|--------|--------|--------|-------|-------|
| View businesses | ✅ | ✅ | ✅ | ✅ |
| Switch business | ✅ | ✅ | ✅ | ✅ |
| View profile | ✅ | ✅ | ✅ | ✅ |
| Edit business | ❌ | ❌ | ✅ | ✅ |
| View settings | ✅ | ✅ | ✅ | ✅ |
| Edit settings | ❌ | ❌ | ✅ | ✅ |

**Check permissions in code:**
```dart
final provider = Provider.of<BusinessProvider>(context);

// Check specific permissions
if (provider.canEditBusiness) {
  // Show edit functionality
}

if (provider.canEditSettings) {
  // Show settings edit
}

// Check role
if (provider.isOwner) {
  // Owner-only features
}

if (provider.isAdminOrOwner) {
  // Admin+ features
}
```

---

## 💡 Best Practices

### 1. Always Check Permissions
```dart
final provider = Provider.of<BusinessProvider>(context, listen: false);

if (provider.canEditBusiness) {
  // Allow editing
} else {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('You do not have permission to edit this business')),
  );
}
```

### 2. Handle Loading States
```dart
Consumer<BusinessProvider>(
  builder: (context, provider, child) {
    if (provider.isLoading) {
      return CircularProgressIndicator();
    }
    
    if (provider.activeBusiness == null) {
      return Text('No business selected');
    }
    
    // Show business data
    return BusinessProfileScreen();
  },
)
```

### 3. Use Consumer for Reactive UI
```dart
Consumer<BusinessProvider>(
  builder: (context, provider, child) {
    return Text(provider.activeBusiness?.name ?? 'No business');
  },
)
```

### 4. Load Businesses After Login
```dart
// In your login success handler
final businessProvider = Provider.of<BusinessProvider>(context, listen: false);
await businessProvider.loadBusinesses();

// Check if we need to show business selection
if (businessProvider.businesses.length > 1) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => BusinessSelectionScreen()),
  );
} else {
  // Go to home screen
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => HomeScreen()),
  );
}
```

---

## 🔄 Common Workflows

### First-Time Setup
1. User logs in
2. System loads businesses via `BusinessProvider.loadBusinesses()`
3. If single business → auto-select and go to home
4. If multiple → show `BusinessSelectionScreen`
5. User selects business
6. System loads settings and members
7. User proceeds to app

### Switching Business
1. User navigates to `BusinessSelectionScreen`
2. User taps different business card
3. System calls `provider.setActiveBusiness(business)`
4. Settings and members reload
5. Success snackbar appears
6. Screen dismisses
7. All app screens reflect new business

### Editing Business Info
1. User views `BusinessProfileScreen`
2. User taps FAB "Edit Business"
3. `EditBusinessScreen` opens with pre-filled data
4. User modifies fields
5. User taps "Save Changes"
6. Validation runs
7. Only changed fields sent to API
8. Success message appears
9. Screen dismisses
10. Profile updates immediately

### Configuring Settings
1. User navigates to `BusinessSettingsScreen`
2. Views current settings (read-only)
3. User taps FAB "Edit Settings"
4. Edit mode activates
5. User modifies tax/numbering/payment terms
6. User taps "Save Settings"
7. Validation runs (tax rate 0-100)
8. Changed fields sent to API
9. Success message appears
10. Edit mode exits
11. Settings update throughout app

---

## 🐛 Troubleshooting

### No businesses showing
```dart
// Check if businesses loaded
final provider = Provider.of<BusinessProvider>(context);
print('Businesses count: ${provider.businesses.length}');

// Force reload
await provider.reloadBusinesses();
```

### Can't edit business
```dart
// Check permissions
final provider = Provider.of<BusinessProvider>(context);
print('Can edit: ${provider.canEditBusiness}');
print('Current role: ${provider.currentUserRole}');
```

### Settings not loading
```dart
// Check active business
final provider = Provider.of<BusinessProvider>(context);
if (provider.activeBusiness == null) {
  print('No active business selected');
} else {
  print('Settings: ${provider.settings}');
}
```

### Token expired errors
```dart
// BusinessService handles token refresh automatically
// If you see persistent 401 errors, user may need to re-login
```

---

## 📚 Additional Resources

- **Phase 2 Overview**: `docs/PHASE_2_IMPLEMENTATION_PLAN.md`
- **Progress Tracker**: `docs/PHASE_2_PROGRESS_TRACKER.md`
- **Testing Checklist**: `docs/PHASE_2_TESTING_CHECKLIST.md`
- **API Integration**: `docs/BUSINESS_PROVIDER_GUIDE.md`

---

## ✨ What's Next

### Remaining Work
- **Day 11**: Testing & Polish (see PHASE_2_TESTING_CHECKLIST.md)

### Future Enhancements
- Team member management screen
- Business statistics dashboard
- Bulk business operations
- Business templates

---

**Phase 2 Status:** 91% Complete  
**Last Updated:** January 5, 2026  
**Ready for Testing:** ✅ YES

*Happy coding!* 🚀
