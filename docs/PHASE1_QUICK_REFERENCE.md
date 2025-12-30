# Phase 1 Quick Reference Guide

**Quick access to essential information for Phase 1 development**

---

## 📋 Daily Checklist

### Every Day
- [ ] Update [Progress Tracker](./PHASE1_PROGRESS.md) with daily log
- [ ] Run `flutter analyze` to check code quality
- [ ] Run `flutter test` to ensure tests pass
- [ ] Commit changes with meaningful messages
- [ ] Review and update task checklist

---

## 🎯 Current Priority Tasks

### Week 1 Priorities (Dec 29 - Jan 4, 2026)
1. ✅ **Documentation Setup** - COMPLETE
2. ⬜ **Create Logging Service** - Replace print statements
3. ⬜ **Fix Warnings** - 3 unused variable warnings
4. ⬜ **API Configuration Review** - Validate all endpoints
5. ⬜ **Authentication Testing** - Test login/logout flow

---

## 📊 Current Metrics

### Code Quality
- **Total Issues**: 690
- **Errors**: 0 ✅
- **Warnings**: 3 ⚠️
- **Info**: 687 ℹ️

### Progress
- **Total Tasks**: ~120
- **Completed**: 8
- **Completion**: ~7%

---

## 🔗 Quick Links

### Documentation
- [Phase 1 Overview](./PHASE1_OVERVIEW.md)
- [Task Checklist](./PHASE1_TASK_CHECKLIST.md)
- [Progress Tracker](./PHASE1_PROGRESS.md)
- [Current State Analysis](./PHASE1_CURRENT_STATE.md)
- [Architecture](./ARCHITECTURE.md)
- [API Documentation](./API_DOCUMENTATION.md)
- [Developer Setup](./DEVELOPER_SETUP.md)

### Project Files
- [Main README](../README.md)
- [API Config](../lib/config/api_config.dart)
- [Main Entry](../lib/main.dart)

---

## 🚀 Common Commands

### Development
```bash
# Run app
flutter run

# Hot reload (while running)
# Press 'r' in terminal

# Hot restart (while running)
# Press 'R' in terminal
```

### Code Quality
```bash
# Analyze code
flutter analyze

# Format code
flutter format .

# Fix auto-fixable issues
dart fix --apply
```

### Testing
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test
flutter test test/models/business_test.dart
```

### Building
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

### Cleaning
```bash
# Clean build
flutter clean

# Get packages
flutter pub get

# Full clean
flutter clean && flutter pub get
```

---

## 🐛 Known Issues & Solutions

### Issue 1: 690 Flutter Analyze Issues
**Status**: Identified  
**Priority**: High  
**Solution**: Systematic cleanup (see [Current State](./PHASE1_CURRENT_STATE.md))

### Issue 2: ~600 Print Statements
**Status**: Identified  
**Priority**: High  
**Action**: Create logging service (Week 1, Day 1-2)

### Issue 3: 3 Unused Variables
**Status**: Identified  
**Priority**: Medium  
**Files**:
- `user_service.dart:479` - variable `businesses`
- `theme_bloc.dart:21` - variable `language`
- `app_permission_handler.dart:20` - variable `st`

### Issue 4: ~50 Deprecation Warnings
**Status**: Identified  
**Priority**: Medium  
**Action**: Update to latest Flutter APIs (Week 1, Day 3-4)

---

## 📝 Git Workflow

### Branch Naming
- `feature/feature-name` - New features
- `bugfix/bug-name` - Bug fixes
- `docs/doc-name` - Documentation updates
- `refactor/refactor-name` - Code refactoring

### Commit Messages (Conventional Commits)
```bash
# Feature
git commit -m "feat: add logging service"

# Bug fix
git commit -m "fix: resolve unused variable warning"

# Documentation
git commit -m "docs: update API documentation"

# Refactor
git commit -m "refactor: improve error handling"

# Test
git commit -m "test: add unit tests for Business model"

# Chore
git commit -m "chore: update dependencies"
```

### Typical Workflow
```bash
# Create feature branch
git checkout -b feature/logging-service

# Make changes
# ... code ...

# Stage changes
git add .

# Commit
git commit -m "feat: implement centralized logging service"

# Push
git push origin feature/logging-service

# Create PR on GitHub/GitLab
```

---

## 🎨 Code Style Guidelines

### Dart Style
- **Line Length**: 80 characters max
- **Indentation**: 2 spaces
- **Naming**:
  - Classes: `PascalCase`
  - Variables: `camelCase`
  - Constants: `SCREAMING_SNAKE_CASE`
  - Files: `snake_case.dart`

### Example
```dart
// Good
class UserService {
  static const String API_BASE_URL = 'https://api.example.com';
  
  Future<User> getCurrentUser() async {
    // Implementation
  }
}

// Bad
class user_service {
  String apiBaseUrl = 'https://api.example.com';
  
  Future<User> GetCurrentUser() async {
    // Implementation
  }
}
```

---

## 🔍 Debugging Tips

### Enable Verbose Logging
```bash
flutter run -v
```

### Use Flutter DevTools
```bash
# Run app in debug mode
flutter run

# Open DevTools (in another terminal)
flutter pub global activate devtools
flutter pub global run devtools
```

### Debug Prints (Temporary Only)
```dart
// Use debugPrint instead of print
import 'package:flutter/foundation.dart';

debugPrint('Debug message: $variable');
```

### Breakpoints
- Set breakpoints in your IDE
- Run in debug mode
- Step through code

---

## 📞 Getting Help

### When Stuck
1. Check [Troubleshooting](./DEVELOPER_SETUP.md#troubleshooting)
2. Run `flutter doctor -v`
3. Check [Flutter Documentation](https://flutter.dev/docs)
4. Search [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)

### Common Solutions
```bash
# Build issues
flutter clean && flutter pub get

# iOS pod issues
cd ios && pod deintegrate && pod install && cd ..

# Gradle issues
cd android && ./gradlew clean && cd ..
```

---

## 📈 Progress Tracking

### Update Progress Daily
1. Open [Progress Tracker](./PHASE1_PROGRESS.md)
2. Add daily log entry
3. Update metrics
4. Note any blockers
5. Plan next steps

### Update Task Checklist
1. Open [Task Checklist](./PHASE1_TASK_CHECKLIST.md)
2. Mark completed tasks with `[x]`
3. Update progress percentage
4. Add notes if needed

---

## 🎯 Week 1 Goals

### Must Complete
- [ ] Create logging service
- [ ] Fix 3 unused variable warnings
- [ ] Replace at least 50% of print statements
- [ ] Validate API configuration
- [ ] Test authentication flow

### Nice to Have
- [ ] Fix some deprecation warnings
- [ ] Add unit tests for models
- [ ] Improve code documentation
- [ ] Optimize imports

---

## 📚 Learning Resources

### Flutter
- [Flutter Docs](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [Flutter YouTube](https://www.youtube.com/c/flutterdev)

### Best Practices
- [Effective Dart](https://dart.dev/guides/language/effective-dart)
- [Flutter Best Practices](https://flutter.dev/docs/development/best-practices)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

---

## ⏰ Time Management

### Recommended Schedule
- **Morning**: High-priority tasks (coding, debugging)
- **Afternoon**: Testing, documentation
- **Evening**: Code review, planning next day

### Time Boxing
- **Coding**: 4-6 hours/day
- **Testing**: 1-2 hours/day
- **Documentation**: 30-60 minutes/day
- **Code Review**: 30 minutes/day

---

## ✅ Definition of Done

### For a Task
- [ ] Code written and tested
- [ ] Tests pass (`flutter test`)
- [ ] No new analyze issues (`flutter analyze`)
- [ ] Code formatted (`flutter format .`)
- [ ] Documentation updated
- [ ] Committed with meaningful message
- [ ] Task marked complete in checklist

### For a Feature
- [ ] All related tasks complete
- [ ] Integration tests pass
- [ ] Manual testing complete
- [ ] Documentation complete
- [ ] Code reviewed
- [ ] Merged to main branch

---

## 🎉 Celebrate Wins!

### Daily Wins
- Fixed a bug ✅
- Completed a task ✅
- Learned something new ✅

### Weekly Wins
- Completed all priority tasks ✅
- Reduced analyze issues ✅
- Improved code quality ✅

---

**Keep This Guide Handy!**  
Bookmark this page for quick reference during Phase 1 development.

---

**Last Updated**: December 29, 2025, 02:10 AM IST  
**Maintained By**: Anurag Mishra
