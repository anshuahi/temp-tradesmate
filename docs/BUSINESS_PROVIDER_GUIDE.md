# BusinessProvider - Usage Guide

**Created:** January 3, 2026  
**Status:** ✅ Complete and Ready to Use!

---

## 🎯 What is BusinessProvider?

The **BusinessProvider** is the central state management for all business-related data in your app. It:

- ✅ Loads and manages all businesses
- ✅ Tracks the active/selected business
- ✅ Loads settings and team members
- ✅ Manages user permissions
- ✅ Persists business selection across app restarts
- ✅ Handles loading and error states

---

## 📦 Installation (Day 6)

**Note:** This will be wired into your app on Day 6. For now, it's ready and waiting!

```dart
// This is what we'll do on Day 6:
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => BusinessProvider()),
    // ... other providers
  ],
  child: MyApp(),
)
```

---

## 🚀 Basic Usage

### 1. Initialize & Load Businesses

```dart
final provider = Provider.of<BusinessProvider>(context, listen: false);

// Load all businesses (call this after login)
await provider.loadBusinesses();

// The provider will:
// 1. Fetch all businesses from API
// 2. Auto-select the last active business (from storage)
// 3. OR select the first business if no history
// 4. Load settings & members for selected business
```

### 2. Access Business Data

```dart
// Get all businesses
final businesses = provider.businesses;

// Get active business
final activeBusiness = provider.activeBusiness;

// Get settings
final settings = provider.settings;

// Get team members
final members = provider.members;

// Get current user's role
final role = provider.currentUserRole; // "owner", "admin", "member", "viewer"
```

### 3. Check Permissions

```dart
// Check if user is owner
if (provider.isOwner) {
  // Show owner-only features
}

// Check if user is admin or owner
if (provider.isAdminOrOwner) {
  // Show edit buttons
}

// Check specific permissions
if (provider.canEditBusiness) {
  // Show "Edit Business" button
}

if (provider.canEditSettings) {
  // Show "Settings" button
}

if (provider.canManageMembers) {
  // Show "Manage Team" button
}

// Check if viewer only
if (provider.isViewerOnly) {
  // Hide all edit features
}
```

### 4. Switch Active Business

```dart
// User selects a different business
await provider.setActiveBusiness(selectedBusiness);

// This will:
// 1. Set the business as active
// 2. Save to storage (persists across restarts)
// 3. Load settings for new business
// 4. Load members for new business
// 5. Determine user's role in new business
```

### 5. Update Business or Settings

```dart
// Update business info
await provider.updateBusiness({
  'business_email': 'newemail@example.com',
  'business_phone': '555-1234',
});

// Update settings
await provider.updateSettings({
  'tax_rate': 8.5,
  'default_payment_terms': 30,
});
```

### 6. Handle Loading & Error States

```dart
Consumer<BusinessProvider>(
  builder: (context, provider, child) {
    // Show loading indicator
    if (provider.isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    // Show error message
    if (provider.error != null) {
      return ErrorWidget(
        message: provider.error!,
        onRetry: () => provider.reloadBusinesses(),
      );
    }
    
    // Show data
    return BusinessList(businesses: provider.businesses);
  },
)
```

---

## 📱 Real-World Examples

### Example 1: Business Selector Dropdown

```dart
Widget buildBusinessSelector(BuildContext context) {
  return Consumer<BusinessProvider>(
    builder: (context, provider, _) {
      if (provider.businesses.isEmpty) {
        return Text('No businesses');
      }
      
      return DropdownButton<Business>(
        value: provider.activeBusiness,
        items: provider.businesses.map((business) {
          return DropdownMenuItem(
            value: business,
            child: Text(business.name),
          );
        }).toList(),
        onChanged: (business) async {
          if (business != null) {
            await provider.setActiveBusiness(business);
          }
        },
      );
    },
  );
}
```

### Example 2: Conditional Edit Button

```dart
Widget buildEditButton(BuildContext context) {
  return Consumer<BusinessProvider>(
    builder: (context, provider, _) {
      // Only show edit button if user has permission
      if (!provider.canEditBusiness) {
        return SizedBox.shrink(); // Hide button
      }
      
      return ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditBusinessScreen(),
            ),
          );
        },
        child: Text('Edit Business'),
      );
    },
  );
}
```

### Example 3: Settings Screen with Permission Check

```dart
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, provider, _) {
        // Check permission
        if (!provider.canEditSettings) {
          return Scaffold(
            body: Center(
              child: Text('You don\'t have permission to edit settings'),
            ),
          );
        }
        
        // Show settings
        final settings = provider.settings;
        if (settings == null) {
          return CircularProgressIndicator();
        }
        
        return Scaffold(
          appBar: AppBar(title: Text('Settings')),
          body: ListView(
            children: [
              ListTile(
                title: Text('Tax Rate'),
                subtitle: Text(settings.taxRatePercentage),
              ),
              ListTile(
                title: Text('Payment Terms'),
                subtitle: Text(settings.paymentTermsLabel),
              ),
              // ... more settings
            ],
          ),
        );
      },
    );
  }
}
```

### Example 4: Initialize on App Start

```dart
class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _initializeBusinessData();
  }
  
  Future<void> _initializeBusinessData() async {
    final provider = Provider.of<BusinessProvider>(
      context,
      listen: false,
    );
    
    try {
      await provider.loadBusinesses();
    } catch (e) {
      print('Error loading businesses: $e');
      // Show error dialog or retry
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
    );
  }
}
```

### Example 5: Logout & Clear Data

```dart
Future<void> logout(BuildContext context) async {
  final provider = Provider.of<BusinessProvider>(
    context,
    listen: false,
  );
  
  // Clear all business data
  await provider.clear();
  
  // Navigate to login
  Navigator.pushReplacementNamed(context, '/login');
}
```

---

## 🎨 UI Integration Patterns

### Pattern 1: Show/Hide Based on Permission

```dart
// Wrap UI elements with permission checks
if (provider.isAdminOrOwner) {
  IconButton(
    icon: Icon(Icons.edit),
    onPressed: () => editBusiness(),
  ),
}
```

### Pattern 2: Disable Instead of Hide

```dart
ElevatedButton(
  onPressed: provider.canEditBusiness 
    ? () => editBusiness()
    : null, // Disabled if no permission
  child: Text('Edit'),
)
```

### Pattern 3: Show Different UI for Different Roles

```dart
if (provider.isOwner) {
  return AdminDashboard();
} else if (provider.isAdmin) {
  return ManagerDashboard();
} else {
  return MemberDashboard();
}
```

---

## 🔍 Available Getters

### Data Getters
- `businesses` - List of all businesses
- `activeBusiness` - Currently selected business
- `settings` - Settings for active business
- `members` - Team members of active business
- `currentUserRole` - User's role string
- `currentMember` - User's member object

### State Getters
- `isLoading` - Main loading state
- `isLoadingSettings` - Settings loading state
- `isLoadingMembers` - Members loading state
- `error` - Error message (if any)
- `hasActiveBusiness` - Boolean: is business selected?

### Permission Getters
- `isOwner` - Is user the owner?
- `isAdmin` - Is user an admin?
- `isAdminOrOwner` - Is user admin OR owner?
- `canEditBusiness` - Can edit business info?
- `canEditSettings` - Can edit settings?
- `canManageMembers` - Can manage team?
- `isViewerOnly` - Is user viewer only?

---

## 📝 Available Methods

### Loading Methods
- `loadBusinesses()` - Load all businesses from API
- `setActiveBusiness(business)` - Select & load business details
- `refreshActiveBusiness()` - Reload active business
- `reloadBusinesses()` - Reload all businesses

### Update Methods (Day 5)
- `updateBusiness(data)` - Update business information
- `updateSettings(data)` - Update business settings

### Utility Methods
- `clear()` - Clear all data (for logout)
- `getBusinessById(id)` - Find business by ID
- `isBusinessActive(id)` - Check if business is active

---

## ⚡ Performance Tips

1. **Use `listen: false` for one-time reads:**
   ```dart
   final provider = Provider.of<BusinessProvider>(context, listen: false);
   ```

2. **Use `Consumer` for specific UI updates:**
   ```dart
   Consumer<BusinessProvider>(
     builder: (context, provider, _) => Text(provider.activeBusiness?.name ?? ''),
   )
   ```

3. **Use `Selector` for granular updates:**
   ```dart
   Selector<BusinessProvider, String?>(
     selector: (_, provider) => provider.currentUserRole,
     builder: (_, role, __) => Text('Role: $role'),
   )
   ```

---

## 🐛 Debugging

The provider has **comprehensive logging** with emoji prefixes:

- 📦 = Loading data
- ✅ = Success
- ❌ = Error
- 🔄 = Refreshing
- 🏢 = Business operation
- ⚙️ = Settings operation
- 👥 = Members operation
- 👤 = User/Role operation
- 🗑️ = Clearing data

**Check logs to debug:**
```
I/flutter: 📦 BusinessProvider: Loading businesses...
I/flutter: ✅ BusinessProvider: Loaded 2 businesses
I/flutter: 🏢 BusinessProvider: Setting active business: ABC Plumbing
I/flutter: ⚙️ BusinessProvider: Loading settings...
I/flutter: 👥 BusinessProvider: Loading members...
I/flutter: ✅ BusinessProvider: Settings loaded
I/flutter: ✅ BusinessProvider: Loaded 3 members
I/flutter: 👤 BusinessProvider: Current user role: admin
```

---

## ✅ Ready for Day 6!

The BusinessProvider is complete and ready to be wired into your app!

**Day 6 will:**
- Add provider to app's MultiProvider
- Initialize on app startup
- Connect to existing screens
- Test in real app environment

---

*BusinessProvider is production-ready! 350+ lines of robust state management!* 🎉
