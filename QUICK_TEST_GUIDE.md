# 🧪 Quick Testing Guide - HillTrack Pulse

## 🚀 Quick Start (5 Minutes)

### 1️⃣ Setup Database (ONE TIME)
```bash
1. Open: https://supabase.com/dashboard/project/throcwjdcvyqygeselvn
2. Click: SQL Editor → New Query
3. Copy ALL content from: database_setup.sql
4. Paste and click: RUN ▶️
5. Verify: Table Editor shows profiles, patients, chat_history
```

### 2️⃣ Create Test User (ONE TIME)
```bash
Supabase Dashboard → Authentication → Users → Add User
Email: volunteer@hilltrack.org
Password: password123
✅ IMPORTANT: Check "Auto Confirm User"
Click: Create User
```

### 3️⃣ Run App
```bash
flutter run
```

---

## ✅ Test Checklist (In Order)

### Test 1: Login ✅
- [ ] Open app → See Landing Screen
- [ ] Click "Get Started"
- [ ] Enter: `volunteer@hilltrack.org` / `password123`
- [ ] Click "Sign In"
- [ ] **✅ SUCCESS**: Redirected to Dashboard

### Test 2: Back Button Fix ⚠️ CRITICAL
- [ ] You're on Dashboard after login
- [ ] Press **Android Back Button**
- [ ] **✅ EXPECTED**: App exits to home screen
- [ ] **❌ FAIL**: Goes back to login (means navigation not fixed)

### Test 3: Persistent Auth 🔒
- [ ] Close app completely (swipe away)
- [ ] Reopen app
- [ ] **✅ EXPECTED**: Directly on Dashboard (no login screen)
- [ ] **❌ FAIL**: Shows login screen (session not saved)

### Test 4: Data Entry 📝
- [ ] Go to "Data Entry" tab
- [ ] Fill form:
  ```
  Name: Test Patient
  Age: 25
  Symptoms: Fever and headache
  Severity: Moderate
  Location: Rangamati Sadar
  ```
- [ ] Click "Submit"
- [ ] **✅ SUCCESS**: Green message "Patient data submitted successfully!"
- [ ] **Verify in Supabase**:
  - Dashboard → Table Editor → patients
  - See your new entry with volunteer_id

### Test 5: Medical Assistant AI 🤖
- [ ] Go to "Medical Assistant" tab
- [ ] Type: "What are the symptoms of malaria?"
- [ ] Press Send
- [ ] **✅ SUCCESS**: AI responds with streaming text
- [ ] Close app and reopen
- [ ] Go back to Medical Assistant
- [ ] **✅ SUCCESS**: Previous conversation still there!
- [ ] **Verify in Supabase**:
  - Dashboard → Table Editor → chat_history
  - See your messages and AI responses

### Test 6: Leaderboard 🏆
- [ ] Go to "Leaderboard" tab
- [ ] **✅ EXPECTED**: See rankings with mock volunteers
- [ ] **✅ EXPECTED**: Your rank shown at top
- [ ] **✅ EXPECTED**: Top 3 on podium

### Test 7: Logout 🚪
- [ ] Click logout button (🚪 icon)
- [ ] **✅ SUCCESS**: Returned to Landing Screen
- [ ] Try to navigate back
- [ ] **✅ EXPECTED**: Can't go back to Dashboard

---

## 🐛 Common Issues & Fixes

| Problem | Cause | Solution |
|---------|-------|----------|
| "Error initializing AI" | Gemini API key | Check `lib/core/constants/api_config.dart` |
| "User not authenticated" | Not logged in | Log in with test account |
| "Failed to submit" | Network or RLS | Check internet, verify Supabase RLS policies |
| Leaderboard empty | No view created | Re-run `database_setup.sql` |
| Can go back to login | Navigation not fixed | Verify `main.dart` StreamBuilder |
| Not staying logged in | Session storage issue | Check Supabase initialization in `main.dart` |

---

## 📱 Test on Device

### Android
```bash
flutter run -d <device-id>
# OR
flutter build apk
# Install: build/app/outputs/flutter-apk/app-release.apk
```

### Web
```bash
flutter run -d chrome
```

---

## 🔍 Debugging Tips

### 1. Check Console Logs
Look for errors in terminal while running app

### 2. Check Supabase Logs
```
Dashboard → Logs → API Logs
See all database queries and errors
```

### 3. Print Current User
Add to any screen:
```dart
final user = Supabase.instance.client.auth.currentUser;
print('Current User: ${user?.email}');
```

### 4. Test Database Access
Supabase Dashboard → SQL Editor:
```sql
SELECT * FROM patients LIMIT 10;
SELECT * FROM chat_history WHERE user_id = 'YOUR_USER_ID';
SELECT * FROM leaderboard_view;
```

---

## 📊 Expected Data in Database

### After Test 4 (Data Entry):
**Table: `patients`**
| volunteer_id | name | age | symptoms | severity | location |
|--------------|------|-----|----------|----------|----------|
| YOUR_UUID | Test Patient | 25 | Fever and headache | Moderate | Rangamati Sadar |

### After Test 5 (Medical Assistant):
**Table: `chat_history`**
| user_id | role | content |
|---------|------|---------|
| YOUR_UUID | user | What are the symptoms of malaria? |
| YOUR_UUID | assistant | Malaria symptoms include... |

### After Setup (Mock Data):
**Table: `patients`**
- 50 patient records
- 5 different volunteer IDs
- Bengali names and locations

---

## ✅ All Tests Passed?

If all 7 tests pass:
🎉 **Congratulations! Your app is production-ready!**

Next steps:
1. Deploy to Google Play / App Store
2. Train volunteers on usage
3. Monitor Supabase Dashboard for real data

---

## 🆘 Still Not Working?

1. **Check Supabase Project Status**
   - Dashboard → Project Settings → General
   - Ensure project is not paused

2. **Verify API Keys Match**
   ```dart
   // lib/core/constants/api_config.dart should have:
   supabaseUrl: 'https://throcwjdcvyqygeselvn.supabase.co'
   supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIsInR5...'
   ```

3. **Clear App Data & Retry**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

4. **Check Flutter Version**
   ```bash
   flutter --version
   # Should be 3.10.0 or higher
   ```

---

## 📞 Support

**Supabase Dashboard**: https://supabase.com/dashboard/project/throcwjdcvyqygeselvn

**Test Credentials**:
- Email: `volunteer@hilltrack.org`
- Password: `password123`

**Database Tables**: profiles, patients, chat_history, leaderboard_view

---

**Last Updated**: January 4, 2026
