# Team Management Implementation Guide

## Summary

I've updated the `TeamManagementScreen` with:
1. ✅ **Responsive design** using MediaQuery to prevent RenderFlex overflow
2. ✅ **Functional UI** for invite, change role, and remove member
3. ✅ **Flexible/Expanded widgets** on all Row children to prevent text overflow

## What Still Needs Implementation

### 1. Add Methods to BusinessService

Add these methods to `/lib/com/tradesmate/app/service/business_service.dart` before the `_handleError` method (around line 270):

```dart
  /// Get current user ID
  String? get currentUserId => _userService.userId;

  /// Invite a member to the business
  /// POST /api/businesses/{id}/members/invite/
  Future<void> inviteMember(String businessId, String email, String role) async {
    try {
      final response = await _dio.post(
        'api/businesses/$businessId/members/invite/',
        data: {
          'email': email,
          'role': role,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Member invitation sent');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Update a member's role
  /// PATCH /api/businesses/{id}/members/{memberId}/
  Future<void> updateMemberRole(
    String businessId,
    String memberId,
    String newRole,
  ) async {
    try {
      final response = await _dio.patch(
        'api/businesses/$businessId/members/$memberId/',
        data: {'role': newRole},
      );
      
      if (response.statusCode == 200) {
        print('✅ Member role updated');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Remove a member from the business
  /// DELETE /api/businesses/{id}/members/{memberId}/
  Future<void> removeMember(String businessId, String memberId) async {
    try {
      final response = await _dio.delete(
        'api/businesses/$businessId/members/$memberId/',
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Member removed');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }
```

### 2. Add Methods to BusinessProvider

Add these methods to `/lib/com/tradesmate/app/provider/business_provider.dart` before the `dispose()` method (around line 352):

```dart
  // ========================================
  // TEAM MANAGEMENT METHODS
  // ========================================

  /// Get current user ID from service
  String? get currentUserId => _businessService.currentUserId;

  /// Invite a new member to the business
  Future<void> inviteMember(String email, String role) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('📧 BusinessProvider: Inviting member: $email as $role');

    try {
      await _businessService.inviteMember(_activeBusiness!.id, email, role);
      
      // Reload members to show the new invitation
      await _loadMembers(_activeBusiness!.id);
      
      print('✅ BusinessProvider: Member invited successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error inviting member: $e');
      rethrow;
    }
  }

  /// Update a member's role
  Future<void> updateMemberRole(String memberId, String newRole) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('🔄 BusinessProvider: Updating member role to $newRole');

    try {
      await _businessService.updateMemberRole(
        _activeBusiness!.id,
        memberId,
        newRole,
      );
      
      // Reload members to get updated data
      await _loadMembers(_activeBusiness!.id);
      
      print('✅ BusinessProvider: Member role updated successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error updating member role: $e');
      rethrow;
    }
  }

  /// Remove a member from the business
  Future<void> removeMember(String memberId) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('🗑️ BusinessProvider: Removing member');

    try {
      await _businessService.removeMember(_activeBusiness!.id, memberId);
      
      // Remove from local list
      _members.removeWhere((m) => m.id == memberId);
      notifyListeners();
      
      print('✅ BusinessProvider: Member removed successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error removing member: $e');
      rethrow;
    }
  }
```

## Files Modified

1. ✅ `/lib/com/tradesmate/app/pages/team_management_screen.dart` - Completely rewritten with:
   - Responsive design using MediaQuery
   - Flexible/Expanded widgets to prevent overflow
   - Functional dialogs for invite, role change, and remove
   - Better error handling and user feedback

## Next Steps

1. Copy the BusinessService methods from above into `business_service.dart`
2. Copy the BusinessProvider methods from above into `business_provider.dart`
3. Test the team management features
4. Verify the API endpoints match your backend (you may need to adjust the URLs)

## RenderFlex Overflow Fixes

The updated `TeamManagementScreen` includes:
- `MediaQuery` for responsive sizing
- `Flexible` widgets wrapping all text in Rows
- `overflow: TextOverflow.ellipsis` on all text that could be long
- Responsive padding and font sizes based on screen width

This pattern should be applied to other screens experiencing overflow issues.
