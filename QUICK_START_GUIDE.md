# 🎯 Testing Quick Start Guide - Step by Step

Panduan praktis untuk memulai menggunakan sistem testing Info Warga.

## 📋 Pre-Flight Checklist

### ✅ System Requirements
- [ ] Flutter SDK installed (`flutter --version`)
- [ ] Dart SDK installed (`dart --version`)
- [ ] Android Studio atau VS Code with Flutter extension
- [ ] Git for version control
- [ ] 5GB free disk space

### ✅ Project Setup
- [ ] Clone/open project
- [ ] Run `flutter pub get`
- [ ] Verify no errors: `flutter analyze`

---

## 🚀 Phase 1: Initial Setup (5 minutes)

### Step 1: Install Dependencies
```bash
cd info_warga
flutter pub get
```

**Expected output**:
```
Got dependencies!
31 packages have newer versions incompatible...
```

### Step 2: Verify Linter Configuration
```bash
flutter analyze
```

**Expected output** (first time):
```
Analyzing info_warga... (5 seconds)

  info_warga on channel stable
```

### Step 3: Run First Test
```bash
flutter test test/models/user_model_test.dart
```

**Expected output**:
```
00:06 +6: All tests passed!
```

✅ **Phase 1 Complete!**

---

## 🧪 Phase 2: Unit Testing (10 minutes)

### Step 1: Run All Unit Tests
```bash
flutter test
```

**Expected output**:
```
00:08 +42: All tests passed!
```

**What's being tested**:
- User Model (6 tests)
- Announcement Model (5 tests)
- Event Model (6 tests)
- Test Helpers (16 tests)
- Widget Basics (4 tests)

### Step 2: Run Specific Test Group
```bash
flutter test -k "User Model"
```

**Expected output**:
```
00:02 +6: All tests passed!
```

### Step 3: View Detailed Test Output
```bash
flutter test --verbose
```

This shows each test as it runs.

### Step 4: Add Your Own Test
Create `test/models/custom_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('My first test', () {
    expect(2 + 2, 4);
  });
}
```

Run it:
```bash
flutter test test/models/custom_test.dart
```

✅ **Phase 2 Complete!**

---

## 🔍 Phase 3: Code Analysis (5 minutes)

### Step 1: Check Code Quality
```bash
flutter analyze
```

**If no issues**:
```
Analyzing info_warga...
✓ (0 issues)
```

**If issues found**:
```
info/warga/lib/example.dart:10:5 - avoid_print
  Use debugPrint instead of print
```

### Step 2: Auto-Fix Issues
```bash
dart fix --apply
```

This automatically fixes many issues.

### Step 3: Format Code
```bash
dart format .
```

This applies standard formatting.

### Step 4: Verify Formatting
```bash
dart format --set-exit-if-changed .
```

Returns exit code 0 if formatted correctly.

✅ **Phase 3 Complete!**

---

## 📊 Phase 4: Coverage Analysis (10 minutes)

### Step 1: Generate Coverage Report
```bash
flutter test --coverage
```

**Expected output**:
```
00:16 +42: All tests passed!
```

**Check if generated**:
```bash
ls coverage/lcov.info
```

### Step 2: View Coverage Metrics (Linux/macOS)

#### Install lcov (if needed):
```bash
# macOS
brew install lcov

# Ubuntu
sudo apt-get install lcov
```

#### Generate HTML report:
```bash
genhtml coverage/lcov.info -o coverage/html
```

#### View in browser:
```bash
open coverage/html/index.html  # macOS
```

### Step 3: View Coverage Metrics (Windows)

Run the automatic script:
```bash
test_coverage.bat
```

This will:
- Generate coverage
- Calculate percentage
- Check 80% threshold
- Show results in console

### Step 4: Identify Untested Code

Open `coverage/html/index.html` in browser:
- **Red lines** = Not tested
- **Green lines** = Tested
- Click files to see details

### Step 5: Add Tests for Untested Code

For each red line, add a test:
```dart
test('specific scenario for red line', () {
  // Test the uncovered code
  final result = someFunction(input);
  expect(result, expectedValue);
});
```

Re-run coverage:
```bash
flutter test --coverage
```

✅ **Phase 4 Complete!**

---

## 🔗 Phase 5: SonarQube Integration (20 minutes)

### Step 1: Install Docker (if needed)

**Windows/Mac**:
- Download from: https://www.docker.com/products/docker-desktop
- Install and run

**Linux**:
```bash
sudo apt-get install docker.io
```

### Step 2: Start SonarQube Server
```bash
docker run -d --name sonarqube -p 9000:9000 sonarqube:latest
```

Wait 30-60 seconds for startup...

### Step 3: Access SonarQube Dashboard
Open browser: http://localhost:9000

**Login**:
- Username: `admin`
- Password: `admin`

**First time**: Change password

### Step 4: Create Project

1. Click "Create Project"
2. Enter project key: `info_warga`
3. Click "Set Up"
4. Select "Locally"
5. Generate token
6. **Save the token** - you'll need it!

### Step 5: Setup Token (Local)

#### Windows:
```cmd
setx SONAR_TOKEN "your-token-here"
```
Restart terminal or VS Code.

#### macOS/Linux:
```bash
export SONAR_TOKEN="your-token-here"
```

### Step 6: Run Analysis

```bash
sonar-scanner
```

Wait for completion (2-5 minutes)

### Step 7: View Results

1. Open: http://localhost:9000
2. Click "Info Warga" project
3. Review metrics:
   - Coverage
   - Bugs
   - Vulnerabilities
   - Code Smells
   - Quality Gate status

✅ **Phase 5 Complete!**

---

## 🤖 Phase 6: Automated Testing (5 minutes)

### Step 1: Run All Tests at Once

```bash
# Windows
run_all_tests.bat

# macOS/Linux
./run_all_tests.sh
```

This automatically:
1. Checks Flutter installation
2. Cleans build
3. Gets dependencies
4. Runs analysis
5. Runs unit tests
6. Generates coverage
7. Checks 80% threshold
8. Runs integration tests
9. Shows comprehensive report

### Step 2: Run Coverage Test

```bash
# Windows
test_coverage.bat

# macOS/Linux
./test_coverage.sh
```

This:
- Generates coverage
- Filters generated files
- Calculates percentage
- Validates against 80% target
- Shows metrics

### Step 3: Schedule Regular Testing

#### Option A: Manual (Weekly)
```bash
# Every Monday morning
run_all_tests.bat
```

#### Option B: Git Hooks (Automatic before commit)

Create `.git/hooks/pre-commit`:
```bash
#!/bin/bash
flutter test
```

Make executable:
```bash
chmod +x .git/hooks/pre-commit
```

✅ **Phase 6 Complete!**

---

## 📈 Continuous Improvement

### Week 1: Setup
- [ ] Run all tests
- [ ] Fix any issues
- [ ] Get coverage to 70%

### Week 2: Integration
- [ ] Setup SonarQube
- [ ] Review dashboard
- [ ] Understand metrics

### Week 3: Improvement
- [ ] Add more tests
- [ ] Reach 75% coverage
- [ ] Fix code smells

### Week 4+: Maintenance
- [ ] Monitor weekly
- [ ] Target 80%+ coverage
- [ ] Zero critical issues

---

## 🐛 Troubleshooting

### Problem: Tests failing
```bash
# Solution:
flutter clean
flutter pub get
flutter test
```

### Problem: Coverage not generated
```bash
# Verify file exists:
ls coverage/lcov.info

# Regenerate:
flutter test --coverage
```

### Problem: SonarQube won't start
```bash
# Check status:
docker ps

# Restart:
docker restart sonarqube

# View logs:
docker logs sonarqube
```

### Problem: Linter errors too strict
Edit `analysis_options.yaml` and disable specific rules:
```yaml
rules:
  avoid_print: false  # if needed
```

### Problem: Can't access SonarQube dashboard
```bash
# Test connection:
curl http://localhost:9000

# If port in use:
docker run -p 9001:9000 sonarqube:latest
# Then access at http://localhost:9001
```

---

## 📚 Documentation Map

| Document | Purpose | When to Read |
|----------|---------|--------------|
| TESTING_README.md | Overview | Starting out |
| TESTING.md | Detailed guide | Need specific help |
| COMPREHENSIVE_TESTING.md | Complete reference | Learning deep |
| SONARQUBE_SETUP.md | SonarQube focus | Setting up analysis |
| TESTING_IMPLEMENTATION_SUMMARY.md | What's done | Project status |
| This file | Quick start | First time use |

---

## ✅ Success Criteria

### Phase 1 ✅
- [ ] Flutter installed
- [ ] Project runs
- [ ] No analysis errors

### Phase 2 ✅
- [ ] All 42 tests passing
- [ ] Can run individual tests
- [ ] Understand test structure

### Phase 3 ✅
- [ ] Code is formatted
- [ ] No linting issues
- [ ] Understand rules

### Phase 4 ✅
- [ ] Coverage report generated
- [ ] Coverage > 70%
- [ ] Can identify untested code

### Phase 5 ✅
- [ ] SonarQube running
- [ ] Project in SonarQube
- [ ] Can see metrics

### Phase 6 ✅
- [ ] Automated scripts work
- [ ] Can run all tests at once
- [ ] Understanding flow

---

## 🎓 Learning Path

```
Day 1: Setup & Unit Tests
  ↓
Day 2: Linting & Code Quality
  ↓
Day 3: Coverage Analysis
  ↓
Day 4: SonarQube Integration
  ↓
Day 5: Continuous Improvement
  ↓
Ongoing: Regular Monitoring
```

---

## 💡 Pro Tips

1. **Pre-commit checks**: Add git hooks to run tests automatically
2. **Rapid feedback**: Use `-k` flag to run specific tests
3. **Coverage goals**: Aim for 80%+ coverage
4. **Regular review**: Check SonarQube dashboard weekly
5. **Team standards**: Establish quality gates together
6. **Quick fixes**: Use `dart fix --apply` regularly
7. **Maintain momentum**: Review and fix issues promptly

---

## 📞 Quick Reference

```bash
# Most Used Commands
flutter test                    # Run all tests
flutter analyze                 # Check quality
dart format .                   # Format code
flutter test --coverage         # Generate coverage
./run_all_tests.sh             # Run everything (Unix)
run_all_tests.bat              # Run everything (Windows)

# View Reports
open coverage/html/index.html  # Coverage report (macOS)
http://localhost:9000          # SonarQube (any OS)
```

---

## 🎉 You're Ready!

You now have:
- ✅ 42+ tests ready to run
- ✅ Code quality monitoring
- ✅ Coverage tracking
- ✅ SonarQube integration
- ✅ Automated scripts
- ✅ Complete documentation

**Next step**: Run `flutter test` and watch all tests pass! 🚀

---

**Remember**: Good testing = Better code = Happier users! 😊

For questions, refer to the main documentation files or Flutter docs.

**Happy Testing!** 🧪✨
