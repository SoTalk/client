# Referral System Integration - Flutter Client

## Overview
The referral system has been fully integrated into the SoTalk Flutter client, following clean architecture principles and matching the existing UI/UX patterns.

## What Was Implemented

### 1. Feature Structure (Clean Architecture)
```
lib/features/referral/
├── data/
│   ├── datasources/
│   │   └── referral_api.dart              # API endpoints
│   ├── models/
│   │   ├── referral_code_model.dart       # + .g.dart (generated)
│   │   ├── referral_stats_model.dart      # + .g.dart (generated)
│   │   ├── referral_item_model.dart       # + .g.dart (generated)
│   │   └── referral_history_model.dart    # + .g.dart (generated)
│   └── repositories/
│       └── referral_repository_impl.dart  # Repository implementation
├── domain/
│   ├── entities/
│   │   ├── referral_code.dart             # Domain entity
│   │   ├── referral_stats.dart            # Domain entity
│   │   ├── referral_item.dart             # Domain entity
│   │   └── referral_history.dart          # Domain entity
│   ├── repositories/
│   │   └── referral_repository.dart       # Repository interface
│   └── usecases/
│       ├── get_my_referral_code.dart      # Use case
│       ├── get_my_referral_stats.dart     # Use case
│       ├── get_my_referral_history.dart   # Use case
│       └── validate_referral_code.dart    # Use case
└── presentation/
    ├── bloc/
    │   ├── referral_bloc.dart             # State management
    │   ├── referral_event.dart            # Events
    │   └── referral_state.dart            # States
    ├── pages/
    │   └── referral_page.dart             # Main referral screen
    └── widgets/
        ├── referral_code_card.dart        # Referral code display widget
        ├── referral_stats_card.dart       # Stats display widget
        └── referral_history_item.dart     # History item widget
```

### 2. API Integration

#### Endpoints Added to `api_constants.dart`:
```dart
// Referral endpoints
static const String referralMyCode = '/referrals/my-code';
static const String referralStats = '/referrals/stats';
static const String referralHistory = '/referrals/history';
static const String referralValidate = '/referrals/validate';
```

#### Auth API Support:
- `generateWallet()` now supports optional `referral_code` parameter
- `verifySignature()` now supports optional `referral_code` and `username` parameters

### 3. Features Implemented

#### A. Referral Code Display (`ReferralCodeCard`)
- Shows user's unique 8-character referral code
- Displays current referral count
- **Copy to clipboard** button
- **Share** button (uses native share)
- Beautiful gradient card design with shadow effects

#### B. Statistics Dashboard (`ReferralStatsCard`)
- **Total Referrals**: Total number of users referred
- **Pending**: Referrals awaiting verification
- **Completed**: Successfully verified referrals
- **Rewarded**: Referrals that have received rewards
- Color-coded stats (purple, orange, green, blue)

#### C. Referral History (`ReferralHistoryItem`)
- List of all referred users
- Shows username with avatar initial
- Status badge (pending/completed/rewarded)
- Formatted timestamp (e.g., "Today at 14:30", "2 days ago")
- Status-based color indicators

#### D. How It Works Section
- Three-step guide:
  1. Share your code
  2. They sign up
  3. Earn rewards
- Icon-based cards with descriptions

### 4. UI/UX Pattern Matching

The referral screens follow the existing SoTalk design system:

- **Theme**: Dark background (`AppColors.darkBackground`) with surface cards (`AppColors.darkSurface`)
- **Typography**: Uses `AppTypography` system (h2, h3, h4, bodyLarge, etc.)
- **Colors**: Primary purple (`AppColors.solanaPurple`) with semantic colors
- **Spacing**: Consistent use of `AppSpacing` constants (sm, md, lg)
- **Icons**: Uses `AppSvgIcon` with `AppIcons` constants
- **Navigation**: Back button with `context.pop()` using GoRouter
- **Loading**: Circular progress with Solana purple color
- **Empty States**: Uses `AppEmptyState` widget with appropriate icons
- **Error Handling**: Consistent error display with retry actions

### 5. State Management (BLoC Pattern)

#### Events:
- `LoadReferralCodeEvent` - Load user's referral code
- `LoadReferralStatsEvent` - Load referral statistics
- `LoadReferralHistoryEvent` - Load referral history with pagination
- `ValidateReferralCodeEvent` - Validate a referral code

#### States:
- `ReferralInitial` - Initial state
- `ReferralLoading` - Loading data
- `ReferralCodeLoaded` - Code loaded successfully
- `ReferralStatsLoaded` - Stats loaded successfully
- `ReferralHistoryLoaded` - History loaded successfully
- `ReferralCodeValidated` - Validation result
- `ReferralError` - Error state with message

### 6. Dependency Injection

All components are registered with `@injectable` and `@lazySingleton`:
- `ReferralApi` - API service
- `ReferralRepository` - Repository
- `GetMyReferralCode` - Use case
- `GetMyReferralStats` - Use case
- `GetMyReferralHistory` - Use case
- `ValidateReferralCode` - Use case
- `ReferralBloc` - State management

The dependency injection has been automatically updated by running:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## How to Use

### 1. Navigate to Referral Page

Add routing in your `router.dart` (or equivalent):
```dart
GoRoute(
  path: '/referrals',
  builder: (context, state) => const ReferralPage(),
),
```

Then navigate from anywhere:
```dart
context.push('/referrals');
```

### 2. Add Referral Code Input to Registration

In your registration/signup screen, add an optional text field:
```dart
TextField(
  controller: _referralCodeController,
  decoration: InputDecoration(
    labelText: 'Referral Code (Optional)',
    hintText: 'Enter referral code',
  ),
  maxLength: 8,
)
```

Then pass it to the registration API:
```dart
final body = {
  'username': username,
  'referral_code': _referralCodeController.text.isNotEmpty
      ? _referralCodeController.text
      : null,
};
```

### 3. Add Menu Item to Access Referrals

In your user profile or settings screen:
```dart
ListTile(
  leading: Icon(Icons.card_giftcard),
  title: Text('Referrals'),
  subtitle: Text('Invite friends and earn rewards'),
  onTap: () => context.push('/referrals'),
)
```

## API Responses

### Get Referral Code Response:
```json
{
  "code": "XY4KL2M9",
  "referral_count": 5,
  "share_url": "https://sotalk.io/ref/XY4KL2M9"
}
```

### Get Referral Stats Response:
```json
{
  "total_referrals": 10,
  "pending_count": 2,
  "completed_count": 7,
  "rewarded_count": 5,
  "total_rewards": 50000000
}
```

### Get Referral History Response:
```json
{
  "items": [
    {
      "id": "uuid",
      "referee_id": "uuid",
      "username": "john_doe",
      "status": "completed",
      "reward_amount": 1000000,
      "created_at": "2025-12-19T10:30:00Z"
    }
  ],
  "total": 10
}
```

## Testing

### Manual Testing Steps:

1. **View Referral Code**
   - Navigate to Referrals page
   - Verify your unique code is displayed
   - Test "Copy Code" button
   - Test "Share" button

2. **View Statistics**
   - Check that stats card shows correct numbers
   - Verify color coding (total/pending/completed/rewarded)

3. **View History**
   - Switch to "History" tab
   - Verify list of referred users
   - Check status badges
   - Verify date formatting

4. **Register with Referral Code**
   - Create new account
   - Enter valid referral code
   - Verify registration succeeds
   - Check referrer's history updates

5. **Error Handling**
   - Disconnect internet
   - Verify error state displays
   - Test retry functionality

## Backend Integration

The Flutter client is now fully integrated with the backend endpoints:

- ✅ `POST /api/v1/auth/register` - Accepts `referral_code` parameter
- ✅ `POST /api/v1/auth/verify` - Accepts `referral_code` parameter
- ✅ `GET /api/v1/referrals/my-code` - Get user's referral code
- ✅ `GET /api/v1/referrals/stats` - Get referral statistics
- ✅ `GET /api/v1/referrals/history` - Get referral history
- ✅ `POST /api/v1/referrals/validate` - Validate referral code

## Next Steps (Optional Enhancements)

1. **Deep Linking**
   - Implement deep links for referral URLs
   - Auto-fill referral code from URL

2. **Share Customization**
   - Add custom share messages
   - Generate QR codes for referral codes

3. **Rewards Display**
   - Show SOL amount earned from referrals
   - Display pending rewards

4. **Push Notifications**
   - Notify when someone uses your code
   - Notify when referral is completed

5. **Leaderboard**
   - Show top referrers
   - Gamification elements

6. **Referral Tiers**
   - Bronze/Silver/Gold status based on referrals
   - Unlock special features

## Troubleshooting

### Code Generation Issues:
```bash
# Clean and regenerate
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Dependency Injection Issues:
```bash
# Regenerate injection config
flutter pub run build_runner build --delete-conflicting-outputs
```

### Import Errors:
- Ensure all imports use relative paths correctly
- Check that generated `.g.dart` files exist
- Verify `injection.dart` is up to date

## Summary

✅ **Completed:**
- Full clean architecture implementation
- BLoC state management
- API integration with referral endpoints
- Beautiful UI matching existing design system
- Copy and share functionality
- Statistics dashboard
- Referral history with pagination
- Dependency injection setup
- Code generation completed

🎨 **Design Highlights:**
- Gradient referral code card with shadow effects
- Color-coded statistics
- Status badges with icons
- Tab-based interface (Overview/History)
- Empty states and error handling
- Pull-to-refresh support
- Responsive layouts

The referral system is now fully functional and ready for use in the SoTalk Flutter app!
