# Flutter Testing Guide - Info Warga

## 📋 Overview
Dokumentasi lengkap untuk testing aplikasi Info Warga menggunakan Flutter dengan integrasi SonarQube.

## 🎯 Testing Yang Tersedia

### 1. Unit Testing
Testing untuk model dan business logic aplikasi.

**Location**: `test/models/`
- `user_model_test.dart` - Testing untuk User Model
- `announcement_model_test.dart` - Testing untuk Announcement Model
- `event_model_test.dart` - Testing untuk Event Model

**Run Unit Tests**:
```bash
flutter test
```

**Run dengan Coverage**:
```bash
flutter test --coverage
```

### 2. Integration Testing
Testing untuk flow lengkap aplikasi dan interaksi antar komponen.

**Location**: `integration_test/app_test.dart`

**Run Integration Tests**:
```bash
flutter test integration_test
```

**Run on Device/Emulator**:
```bash
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart
```

### 3. Linter & Static Analysis
Analisis kode statis untuk memastikan kualitas kode.

**Configuration**: `analysis_options.yaml`

**Run Analysis**:
```bash
flutter analyze
```

**Check Formatting**:
```bash
dart format --set-exit-if-changed .
```

**Fix Formatting**:
```bash
dart format .
```

### 4. Test Coverage
Mengukur coverage kode dengan threshold 80% sesuai standar SonarQube.

**Generate Coverage**:
```bash
# Windows
test_coverage.bat

# Linux/Mac
./test_coverage.sh
```

**View HTML Report**:
```bash
# Generate HTML report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # Mac
start coverage/html/index.html # Windows
```

### 5. SonarQube Integration
Integrasi dengan SonarQube untuk continuous code quality monitoring.

**Configuration Files**:
- `sonar-project.properties` - SonarQube project configuration
- `sonarqube-config.json` - Quality gate definitions

**Run SonarQube Analysis**:
```bash
sonar-scanner
```

**Requirements**:
- SonarQube Server (local atau cloud)
- SonarQube Scanner installed
- Valid authentication token

## 🚀 Quick Start

### Run All Tests (Comprehensive)
```bash
# Windows
run_all_tests.bat

# Linux/Mac
chmod +x run_all_tests.sh
./run_all_tests.sh
```

This will run:
1. Environment check
2. Clean and prepare
3. Linting & code analysis
4. Unit tests
5. Coverage analysis
6. Integration tests
7. SonarQube preparation

## 📊 Coverage Requirements

Sesuai dengan standar SonarQube:
- **Minimum Coverage**: 80%
- **Maximum Duplicated Lines**: 3%
- **Code Complexity**: Threshold 15

## 🛠️ Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Install Testing Tools

#### For Coverage (Optional but Recommended)

**Linux**:
```bash
sudo apt-get install lcov
```

**macOS**:
```bash
brew install lcov
```

**Windows**:
- Download from: http://ltp.sourceforge.net/coverage/lcov.php
- Or use Chocolatey: `choco install lcov`

#### For SonarQube

1. Download SonarQube Scanner:
   - https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/

2. Configure SonarQube Server:
   - Update `sonar-project.properties` with your server URL
   - Add authentication token

### 3. Configure Environment Variables (for SonarQube)
```bash
# Add to your .bashrc or .bash_profile (Linux/Mac)
export SONAR_HOST_URL="http://localhost:9000"
export SONAR_TOKEN="your-token-here"

# Windows - Add to System Environment Variables
SONAR_HOST_URL=http://localhost:9000
SONAR_TOKEN=your-token-here
```

## 📝 Writing Tests

### Unit Test Example
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:info_warga/models/user_model.dart';

void main() {
  group('User Model Tests', () {
    test('User should be created from JSON correctly', () {
      // Arrange
      final json = {
        'id': '123',
        'name': 'John Doe',
        'email': 'john@example.com',
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, '123');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
    });
  });
}
```

### Integration Test Example
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:info_warga/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login flow test', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Find and tap login button
    final loginButton = find.text('Login');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Verify navigation
    expect(find.text('Home'), findsOneWidget);
  });
}
```

## 🔍 Linter Rules

The project uses strict linting rules. Key rules include:

- `avoid_print: true` - Use debugPrint instead
- `prefer_const_constructors: true` - Use const where possible
- `always_declare_return_types: true` - Always specify return types
- `prefer_single_quotes: true` - Use single quotes for strings

View full configuration in `analysis_options.yaml`.

## 📈 CI/CD Integration

### GitHub Actions Example
```yaml
name: Flutter Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test --coverage
      - run: flutter analyze
      - name: SonarQube Scan
        uses: sonarsource/sonarqube-scan-action@master
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
          SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

## 🐛 Troubleshooting

### Coverage Not Generated
```bash
# Clean and regenerate
flutter clean
flutter pub get
flutter test --coverage
```

### Integration Tests Fail
```bash
# Make sure emulator/device is running
flutter devices

# Run with verbose output
flutter test integration_test -v
```

### SonarQube Connection Issues
```bash
# Test connection
curl -u $SONAR_TOKEN: $SONAR_HOST_URL/api/system/status

# Verify scanner installation
sonar-scanner --version
```

## 📚 Additional Resources

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [SonarQube Documentation](https://docs.sonarqube.org/)
- [Dart Analysis Options](https://dart.dev/guides/language/analysis-options)
- [Integration Testing](https://docs.flutter.dev/testing/integration-tests)

## 📞 Support

Jika mengalami masalah, periksa:
1. Flutter version: `flutter --version`
2. Dependencies: `flutter pub get`
3. Analyzer: `flutter analyze`
4. Test files: Pastikan semua import sudah benar

## ✅ Checklist Sebelum Commit

- [ ] All tests passing: `flutter test`
- [ ] No analysis issues: `flutter analyze`
- [ ] Code formatted: `dart format .`
- [ ] Coverage >= 80%: `./test_coverage.sh` atau `test_coverage.bat`
- [ ] Integration tests passing (if applicable)

## 📄 License

This testing setup is part of the Info Warga project.
