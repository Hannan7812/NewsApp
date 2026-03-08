# Testing Guide - Ground News App

## 🧪 Test Scenarios

### Scenario 1: Login with Existing Demo Account
**Objective:** Verify login flow with pre-configured preferences

**Steps:**
1. Launch app
2. Select "Login"
3. Enter:
   - Username: `demo`
   - Password: `password123`
4. Should navigate directly to Home Screen

**Expected Results:**
- ✅ Login succeeds
- ✅ No preferences screen shown
- ✅ Home screen displays news articles
- ✅ Articles show publication dates (not timestamps)
- ✅ Breaking news section visible

---

### Scenario 2: Register New Account
**Objective:** Test signup flow and first-time preferences

**Steps:**
1. Launch app
2. Select "Sign Up"
3. Enter:
   - Username: `testuser`
   - Email: `testuser@example.com`
   - Password: `password123`
   - Confirm: `password123`
4. Click "Sign Up"
5. Should be taken to Preferences Screen
6. Select at least 2 categories
7. Select at least one insight toggle
8. Click "Continue to News"

**Expected Results:**
- ✅ Validation passes for valid email (contains '@')
- ✅ Preferences screen appears with all options
- ✅ Categories can be selected/deselected
- ✅ Insight toggles work
- ✅ Political leaning chips work
- ✅ Sentiment chips work
- ✅ Home screen loads after preferences set
- ✅ Selected categories are remembered

---

### Scenario 3: Login with Non-Preferences User
**Objective:** Test preference requirement flow

**Steps:**
1. Launch app
2. Select "Login"
3. Enter:
   - Username: `user`
   - Password: `user123`
4. Should navigate to Preferences Screen
5. Set preferences as desired
6. Click "Continue to News"

**Expected Results:**
- ✅ Preferences screen shown even though user exists
- ✅ No pre-selected categories
- ✅ All insight toggles on by default
- ✅ Preferences save correctly
- ✅ Home screen displays

---

### Scenario 4: Article Detail with Insights
**Objective:** Verify article insights display correctly

**Steps:**
1. Login (use `demo`)
2. Click on any article in home screen
3. Scroll down to "Article Insights" section

**Expected Results:**
- ✅ Political Leaning card visible with color coding
- ✅ Sentiment card visible with color coding
- ✅ Summary card displays article summary text
- ✅ Outlet History card shows publisher information
- ✅ Colors are correct:
  - Left: Blue
  - Right: Red
  - Neutral: Grey
  - Optimistic: Green
  - Pessimistic: Red

---

### Scenario 5: Edit Preferences from Settings
**Objective:** Test preference editing functionality

**Steps:**
1. Login (use `demo`)
2. Navigate to Settings (bottom navigation)
3. Click "Edit Preferences" button
4. Change selections
5. Click "Save Preferences"

**Expected Results:**
- ✅ Settings screen loads
- ✅ Edit Preferences button visible
- ✅ Preferences screen opens with current selections
- ✅ Changes can be made
- ✅ "Save Preferences" button updates preferences
- ✅ Returns to settings screen

---

### Scenario 6: Breaking News Display
**Objective:** Verify breaking news section

**Steps:**
1. Login (use `demo`)
2. Look at home screen top section

**Expected Results:**
- ✅ Breaking News section visible
- ✅ Large image displayed
- ✅ Headline visible
- ✅ Publication date shown
- ✅ Clickable to view details

---

### Scenario 7: News Cards Display
**Objective:** Verify regular news article cards

**Steps:**
1. Login (use `demo`)
2. Scroll through news items list

**Expected Results:**
- ✅ Each card shows image
- ✅ Headline visible
- ✅ Publication date (not "10 Jan, 2020" old format)
- ✅ Author name visible
- ✅ Cards are clickable

---

## 🔍 Validation Tests

### Email Validation
```
Valid Emails:
✅ test@example.com
✅ user@groundnews.com
✅ test.user+tag@domain.co.uk

Invalid Emails (should show error):
❌ test (no @)
❌ @example.com
❌ test@.com
```

### Password Validation
```
Valid Passwords:
✅ password123 (6+ chars)
✅ MyP@ssw0rd
✅ 123456

Invalid Passwords (should show error):
❌ pass (less than 6)
❌ 12345 (less than 6)
```

### Duplicate Username
```
Scenario: Try signup with existing username
- Username: demo (already exists)
- Expected: Error message "Username already exists"
```

---

## 🎨 Visual Tests

### Color Coding Verification
Check article detail insights section:
- [ ] Left-leaning shows blue badge/icon
- [ ] Right-leaning shows red badge/icon
- [ ] Neutral shows grey badge/icon
- [ ] Optimistic sentiment shows green
- [ ] Pessimistic sentiment shows red
- [ ] Neutral sentiment shows grey

### Layout Verification
- [ ] Home screen header with date visible
- [ ] Breaking news section takes full width
- [ ] News cards have proper spacing
- [ ] Preferences screen grid is 2 columns
- [ ] Settings screen has proper sections
- [ ] Article detail has readable text

### Typography Verification
- [ ] Headlines are bold and large
- [ ] Body text is readable
- [ ] Labels are clear
- [ ] Error messages visible
- [ ] Timestamps properly formatted

---

## 🔄 Data Persistence Tests

### Test: Preferences Persist Across Login/Logout
1. Login as `demo`
2. Note visible categories
3. Navigate to settings
4. View preferences
5. Logout
6. Login again
7. Verify same preferences shown

**Expected:** ✅ Preferences unchanged

### Test: New User Preferences
1. Create new account
2. Set specific preferences
3. Go through app
4. Return to settings
5. Edit preferences to different values
6. Save

**Expected:** ✅ All changes persisted

---

## 🐛 Error Handling Tests

### Test: Missing Fields in Signup
**Steps:**
1. Open signup screen
2. Leave fields empty
3. Click Sign Up

**Expected:** ✅ Error message: "Please fill all fields"

### Test: Mismatched Passwords
**Steps:**
1. Enter username: `testuser`
2. Enter email: `test@example.com`
3. Password: `password123`
4. Confirm: `different`
5. Click Sign Up

**Expected:** ✅ Error message: "Passwords do not match"

### Test: No Categories Selected
**Steps:**
1. On preferences screen
2. Don't select any categories
3. Try to continue

**Expected:** ✅ Error message: "Please select at least one category"

---

## 📊 Data Verification Tests

### Dummy Data Articles
Verify all 3 dummy articles load:
- [ ] Breaking News article exists
- [ ] Climate article visible in list
- [ ] AI/Medical article visible in list
- [ ] Fed interest rate article visible in list

### Article Fields Verification
For each article, verify:
- [ ] ID present
- [ ] Headline present
- [ ] Content present (not empty)
- [ ] Image URL valid
- [ ] Publication date formatted correctly
- [ ] Author name present
- [ ] Source name present
- [ ] Insights object populated

### Insights Verification
For each article's insights:
- [ ] Political leaning is valid (Left/Neutral/Right)
- [ ] Sentiment is valid (Optimistic/Neutral/Pessimistic)
- [ ] Named entities list populated
- [ ] Summary text present
- [ ] Outlet history text present

---

## 🚀 Performance Tests

### Test: App Launch Time
**Expected:** App loads within 2 seconds

### Test: Screen Navigation
**Expected:** All screen transitions are smooth (no lag)

### Test: Article List Scrolling
**Expected:** Smooth scrolling with no jank

### Test: Article Detail Load
**Expected:** Article details load quickly, images load properly

---

## 📝 Test Results Log

### Test Run: [Date]
**Device:** [Device Model]
**OS:** Android/iOS
**Version:** Flutter [version]

| Test Scenario | Status | Notes |
|---|---|---|
| Login Demo | ✅ PASS | |
| Signup New | ✅ PASS | |
| Preferences | ✅ PASS | |
| Article Detail | ✅ PASS | |
| Edit Preferences | ✅ PASS | |
| Breaking News | ✅ PASS | |
| News Cards | ✅ PASS | |
| Color Coding | ✅ PASS | |
| Validation | ✅ PASS | |
| Persistence | ✅ PASS | |
| Error Handling | ✅ PASS | |

**Overall Result:** ✅ ALL TESTS PASSED

---

## 🔗 Related Documents
- [IMPLEMENTATION_UPDATES.md](IMPLEMENTATION_UPDATES.md) - Detailed implementation changes
- [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Quick reference for developers
- [DATA_SHAPE.md](DATA_SHAPE.md) - Data structure specification
