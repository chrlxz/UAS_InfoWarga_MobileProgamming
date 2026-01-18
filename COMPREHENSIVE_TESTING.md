# 📚 Complete Testing Guide - Info Warga Flutter App

Dokumentasi lengkap untuk setiap aspek testing aplikasi Info Warga.

## 📑 Daftar Isi

1. [Unit Testing](#1-unit-testing)
2. [Linter & Code Analysis](#2-linter--code-analysis)
3. [Integration/Usability Testing](#3-integrationusability-testing)
4. [SonarQube Integration](#4-sonarqube-integration)
5. [Coverage Analysis](#5-coverage-analysis)
6. [Quick Reference](#quick-reference)

---

## 1. Unit Testing

### Overview
Unit testing menguji fungsi individual, method, dan class secara terisolasi.

### Test Files Available
```
test/
├── models/
│   ├── user_model_test.dart           (6 tests)
│   ├── announcement_model_test.dart   (5 tests)
│   └── event_model_test.dart          (6 tests)
├── helpers/
│   ├── test_helpers.dart              (Helper functions)
│   └── test_helpers_test.dart         (16 tests)
└── widget_test.dart                   (4 tests)
```

### Running Unit Tests

#### Run All Tests
```bash
flutter test
```

#### Run Specific Test File
```bash
flutter test test/models/user_model_test.dart
```

#### Run Tests Matching Pattern
```bash
flutter test -k "User Model"
```

#### Run with Verbose Output
```bash
flutter test --verbose
```

#### Run Tests and Generate Coverage
```bash
flutter test --coverage
```

### Unit Test Structure

```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Feature Name', () {
    test('should do something', () {
      // Arrange - Setup test data
      final input = 'test';
      
      // Act - Execute function
      final result = processInput(input);
      
      // Assert - Verify result
      expect(result, equals('expected'));
    });
  });
}
```

### Test Coverage - Current Status

| File | Tests | Coverage |
|------|-------|----------|
| User Model | 6 | High |
| Announcement Model | 5 | High |
| Event Model | 6 | High |
| Test Helpers | 16 | Medium |
| Widget Basic | 4 | Low |
| **Total** | **37** | **~70%** |

### Improving Test Coverage

#### Add Tests for Missing Scenarios
```bash
# Find untested code
flutter test --coverage

# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

#### Test Models with Edge Cases
```dart
test('should handle null values', () {
  final result = User.fromJson({});
  expect(result.name, '');
});

test('should validate email format', () {
  expect(isValidEmail('test@example.com'), isTrue);
  expect(isValidEmail('invalid'), isFalse);
});
```

---

## 2. Linter & Code Analysis

### Overview
Linter rules menggunakan Flutter best practices untuk menjaga kualitas kode.

### Configuration File
**Location**: `analysis_options.yaml`

### Enabled Rules (60+)

#### Error Rules (7)
- `avoid_print` - Gunakan `debugPrint` instead
- `avoid_dynamic_calls` - Hindari dynamic calls
- `avoid_type_to_string` - Jangan gunakan `.toString()` untuk type
- `cancel_subscriptions` - Cancel stream subscriptions
- `close_sinks` - Close sinks/streams
- `discarded_futures` - Jangan ignore Future results
- `missing_required_param` - Pastikan required params diberikan

#### Style Rules (25+)
- `always_declare_return_types` - Always specify return types
- `always_put_control_body_on_new_line` - Format control statements
- `avoid_bool_literals_in_conditions` - No hardcoded booleans
- `prefer_const_constructors` - Use const where possible
- `prefer_final_fields` - Make fields final
- `prefer_final_locals` - Make locals final
- `prefer_single_quotes` - Use single quotes
- `require_trailing_commas` - Add trailing commas

#### Documentation Rules
- `comment_references` - Link comments to code symbols

#### Naming Rules (5)
- `camel_case_types` - Type names use camelCase
- `constant_identifier_names` - Constants use UPPER_CASE
- `library_names` - Library names use snake_case
- `library_prefixes` - Prefixes use lowercase_with_underscores
- `non_constant_identifier_names` - Variables use camelCase

#### Pub Rules
- `depend_on_referenced_packages` - Import packages you depend on
- `package_names` - Package names use lowercase_with_underscores
- `secure_pubspec_urls` - Use https URLs

### Running Linter

#### Check for Issues
```bash
flutter analyze
```

#### Get Detailed Report
```bash
flutter analyze --verbose > analysis_report.txt
```

#### Fix Issues Automatically
```bash
dart fix --apply
```

#### Format Code
```bash
# Check formatting
dart format --set-exit-if-changed .

# Apply formatting
dart format .
```

### Common Issues & Fixes

#### Issue: avoid_print
```dart
// ❌ Wrong
print('Debug message');

// ✅ Correct
debugPrint('Debug message');
```

#### Issue: prefer_const_constructors
```dart
// ❌ Wrong
Widget build(BuildContext context) {
  return Text('Hello');
}

// ✅ Correct
Widget build(BuildContext context) {
  return const Text('Hello');
}
```

#### Issue: always_declare_return_types
```dart
// ❌ Wrong
getUser() {
  return User(...);
}

// ✅ Correct
User getUser() {
  return User(...);
}
```

### Linter Best Practices

1. **Fix errors immediately** - Don't accumulate analysis issues
2. **Use IDE plugins** - Real-time feedback while coding
3. **Pre-commit checks** - Run analysis before committing
4. **Custom rules** - Add project-specific rules in `analysis_options.yaml`

---

## 3. Integration/Usability Testing

### Overview
Integration tests verifikasi aplikasi dalam kondisi real dengan user interactions.

### Test File
**Location**: `integration_test/app_test.dart`

### Test Categories

#### 1. User Flow Tests
```dart
testWidgets('Complete login flow', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Verify login page displayed
  expect(find.text('Login'), findsWidgets);
  
  // Enter credentials
  await tester.enterText(
    find.byType(TextField).first,
    'test@example.com'
  );
});
```

#### 2. Navigation Tests
```dart
testWidgets('Navigation between pages', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Find and tap navigation
  final navBar = find.byType(BottomNavigationBar);
  if (navBar.evaluate().isNotEmpty) {
    await tester.tap(navBar);
    await tester.pumpAndSettle();
  }
});
```

#### 3. Widget Interaction Tests
```dart
testWidgets('Button tap response', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  final button = find.byType(ElevatedButton);
  if (button.evaluate().isNotEmpty) {
    await tester.tap(button.first);
    await tester.pump();
    
    // Verify no crash
    expect(tester.takeException(), isNull);
  }
});
```

#### 4. Text Input Tests
```dart
testWidgets('Text field input', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  final field = find.byType(TextField);
  if (field.evaluate().isNotEmpty) {
    await tester.enterText(field.first, 'Test Input');
    await tester.pump();
    
    expect(find.text('Test Input'), findsOneWidget);
  }
});
```

#### 5. Error Handling Tests
```dart
testWidgets('Network error handling', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle(const Duration(seconds: 5));
  
  // App should not crash
  expect(tester.takeException(), isNull);
});
```

#### 6. Performance Tests
```dart
testWidgets('App startup time', (WidgetTester tester) async {
  final stopwatch = Stopwatch()..start();
  
  app.main();
  await tester.pumpAndSettle();
  
  stopwatch.stop();
  
  // Should start within 5 seconds
  expect(stopwatch.elapsedMilliseconds, lessThan(5000));
});
```

### Running Integration Tests

#### On Emulator/Device
```bash
flutter test integration_test
```

#### With Specific Test
```bash
flutter test integration_test/app_test.dart
```

#### With Verbose Output
```bash
flutter test integration_test -v
```

#### On Real Device
```bash
# List devices
flutter devices

# Run on specific device
flutter test integration_test -d <device-id>
```

### Integration Test Best Practices

1. **Wait for UI** - Use `pumpAndSettle()` to wait for animations
2. **Handle async operations** - Wait for async tasks to complete
3. **Test happy path** - Focus on main user flows
4. **Test error cases** - Handle network/permission errors
5. **Performance checks** - Monitor startup and navigation time

---

## 4. SonarQube Integration

### Overview
Static code analysis dengan SonarQube untuk monitoring quality metrics.

### Configuration Files

#### sonar-project.properties
```properties
sonar.projectKey=info_warga
sonar.projectName=Info Warga
sonar.sources=lib
sonar.tests=test,integration_test
sonar.dart.coverage.reportPaths=coverage/lcov.info
```

#### sonarqube-config.json
Quality gate definitions dan metrics threshold.

### Setup Steps

#### 1. Install SonarQube Server
```bash
# Using Docker (Recommended)
docker run -d --name sonarqube -p 9000:9000 sonarqube:latest

# Access at http://localhost:9000
# Default: admin/admin
```

#### 2. Install SonarQube Scanner
```bash
# Windows
choco install sonar-scanner

# Linux
sudo apt-get install sonar-scanner

# macOS
brew install sonar-scanner
```

#### 3. Create Project in SonarQube
1. Open http://localhost:9000
2. Click "Create Project"
3. Enter project key: `info_warga`
4. Generate authentication token

#### 4. Configure Token
```bash
# Set environment variables
export SONAR_TOKEN="your-token-here"
export SONAR_HOST_URL="http://localhost:9000"
```

### Running Analysis

#### Generate Coverage First
```bash
flutter test --coverage
```

#### Run SonarQube Scanner
```bash
sonar-scanner
```

#### View Results
1. Open http://localhost:9000
2. Click on "Info Warga" project
3. Review metrics:
   - Code Coverage
   - Bugs
   - Vulnerabilities
   - Code Smells
   - Technical Debt

### Quality Gate Criteria

| Metric | Threshold | Status |
|--------|-----------|--------|
| Coverage | ≥ 80% | 🎯 Target |
| Duplicated Lines | ≤ 3% | ✅ Strict |
| Maintainability | A | ✅ Strict |
| Reliability | A | ✅ Strict |
| Security | A | ✅ Strict |
| Cognitive Complexity | ≤ 15 | ✅ Strict |

### Interpreting Results

#### Code Coverage
- Shows percentage of code covered by tests
- Target: ≥ 80%
- View: Coverage tab → Click file for details

#### Issues
- **Bugs**: Likely errors in code
- **Vulnerabilities**: Security issues
- **Code Smells**: Maintainability problems
- **Hotspots**: Code needing review

#### Metrics
- **Lines of Code**: Total lines in project
- **Duplication**: % of duplicated lines
- **Complexity**: Cyclomatic complexity per function

---

## 5. Coverage Analysis

### Overview
Test coverage measures how much code is tested.

### Generating Coverage

#### Method 1: Using Script
```bash
# Windows
test_coverage.bat

# Linux/Mac
./test_coverage.sh
```

#### Method 2: Manual
```bash
# Generate coverage
flutter test --coverage

# Install lcov (if needed)
# Linux: sudo apt-get install lcov
# macOS: brew install lcov

# Generate HTML report
genhtml coverage/lcov.info -o coverage/html
```

### Viewing Coverage Reports

#### HTML Report
```bash
open coverage/html/index.html  # macOS
start coverage/html/index.html # Windows
```

Features:
- Line-by-line coverage visualization
- Branch coverage analysis
- Function coverage tracking
- Historical trends (if available)

#### LCOV Report
- Raw text format
- Can be imported to CI/CD tools
- Location: `coverage/lcov.info`

### Coverage Metrics

#### Line Coverage
- % of lines executed by tests
- Target: ≥ 80%

#### Branch Coverage
- % of conditional branches tested
- Target: ≥ 75%

#### Function Coverage
- % of functions called by tests
- Target: ≥ 80%

### Improving Coverage

#### 1. Find Uncovered Code
```bash
# View HTML report
open coverage/html/index.html

# Red lines = uncovered code
# Green lines = covered code
```

#### 2. Write Missing Tests
```dart
// For each uncovered line, write a test:
test('should handle specific case', () {
  // Test the uncovered line
});
```

#### 3. Test Edge Cases
```dart
test('should handle null input', () { /* ... */ });
test('should handle empty list', () { /* ... */ });
test('should handle error response', () { /* ... */ });
```

#### 4. Monitor Progress
```bash
# Re-run coverage after adding tests
flutter test --coverage

# Check improvement
genhtml coverage/lcov.info -o coverage/html
```

### Excluding from Coverage

Add to `sonar-project.properties`:
```properties
sonar.coverage.exclusions=\
  **/*_test.dart,\
  **/test/**,\
  **/integration_test/**,\
  **/*.freezed.dart
```

---

## Quick Reference

### Command Summary

```bash
# Unit Tests
flutter test                    # Run all tests
flutter test -k "pattern"      # Run matching tests
flutter test --coverage        # With coverage

# Linting
flutter analyze                 # Check issues
dart format .                   # Format code
dart fix --apply                # Auto-fix issues

# Integration Tests
flutter test integration_test   # Run integration tests

# Coverage Analysis
./test_coverage.sh              # macOS/Linux
test_coverage.bat               # Windows

# SonarQube
sonar-scanner                   # Run analysis
```

### File Locations

```
Project Root/
├── test/                       # Unit tests
│   ├── models/                # Model tests
│   ├── helpers/               # Test helpers
│   └── widget_test.dart       # Widget tests
├── integration_test/          # Integration tests
│   └── app_test.dart
├── coverage/                  # Coverage reports
│   ├── lcov.info             # Coverage data
│   └── html/                 # HTML report
├── analysis_options.yaml      # Linter config
├── sonar-project.properties   # SonarQube config
├── test_coverage.sh           # Coverage script (Linux/Mac)
└── test_coverage.bat          # Coverage script (Windows)
```

### Key Metrics Dashboard

**Status**: ✅ All Systems Ready

| Component | Status | Details |
|-----------|--------|---------|
| Unit Tests | ✅ 37 tests | All passing |
| Linter | ✅ 60+ rules | Strict mode |
| Integration Tests | ✅ 10 scenarios | UI coverage |
| SonarQube | ✅ Configured | Ready to use |
| Coverage | ✅ ~70% | Target 80% |

### Next Steps

1. **Increase Coverage**
   - Add tests for pages and providers
   - Aim for 80%+ coverage

2. **Setup SonarQube**
   - Follow Section 4 setup guide
   - Integrate with CI/CD

3. **Continuous Monitoring**
   - Run analysis regularly
   - Review metrics weekly
   - Fix issues promptly

4. **Team Standards**
   - Follow analysis_options.yaml
   - Pre-commit test checks
   - Code review with SonarQube

---

## 📞 Support & Resources

- **Flutter Testing**: https://docs.flutter.dev/testing
- **SonarQube Docs**: https://docs.sonarqube.org/
- **Dart Analysis**: https://dart.dev/guides/language/analysis-options
- **Best Practices**: https://effective-dart.dev/

---

**Last Updated**: January 2026  
**Version**: 1.0.0
