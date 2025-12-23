# SoTalk Flutter - Complete Feature Plan (All 10 Features)

## 📁 All Features to Implement:

1. ✅ **auth** - Authentication (Wallet connection)
2. ✅ **messaging** - Conversations & Chat
3. ✅ **wallet** - Wallet balance & transactions
4. ✅ **payments** - Send/receive payments in chat
5. ✅ **groups** - Group chats
6. ✅ **channels** - Broadcast channels
7. ✅ **media** - Image/video/file uploads
8. ✅ **privacy** - Privacy settings, blocking
9. ✅ **status** - Stories/status updates
10. ✅ **contacts** - Contact management

---

## 🎯 Feature-by-Feature Implementation Plan

### **Phase 1: Foundation (Day 1 - Morning)**
Core infrastructure for all features.

**Tasks:**
- [x] pubspec.yaml
- [x] Folder structure (all 10 features)
- [x] Core constants (API, Storage, App)
- [x] Dio client + interceptor
- [x] Network info
- [x] Error handling
- [x] Validators & utilities
- [x] Theme
- [ ] **DI setup (GetIt + Injectable)**
- [ ] **GoRouter navigation**
- [ ] **main.dart & app.dart**
- [ ] **Deep link config (Android/iOS)**

---

### **Phase 2: Feature #1 - Authentication (Day 1 Afternoon - Day 2)** 🔐

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/auth/domain/
├── entities/user.dart
├── repositories/auth_repository.dart
└── usecases/
    ├── connect_wallet.dart
    ├── verify_signature.dart
    ├── get_current_user.dart
    └── logout.dart
```

**Data Layer:**
```dart
lib/features/auth/data/
├── models/
│   ├── user_model.dart (Freezed)
│   ├── auth_challenge_model.dart
│   └── auth_response_model.dart
├── datasources/
│   ├── auth_api.dart (Retrofit)
│   ├── auth_local_datasource.dart
│   └── wallet_deep_link_handler.dart
└── repositories/auth_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/auth/presentation/
├── bloc/
│   ├── auth_bloc.dart
│   ├── auth_event.dart
│   └── auth_state.dart
├── pages/
│   ├── welcome_page.dart
│   └── connect_wallet_page.dart
└── widgets/wallet_button.dart
```

**Test:** Login with Phantom/Solflare, auto-login works ✅

---

### **Phase 3: Feature #2 - Messaging (Day 3)** 💬

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/messaging/domain/
├── entities/
│   ├── conversation.dart
│   ├── message.dart
│   └── participant.dart
├── repositories/message_repository.dart
└── usecases/
    ├── get_conversations.dart
    ├── get_messages.dart
    ├── send_message.dart
    └── mark_as_read.dart
```

**Data Layer:**
```dart
lib/features/messaging/data/
├── models/
│   ├── conversation_model.dart (Freezed)
│   ├── message_model.dart (Freezed)
│   └── participant_model.dart (Freezed)
├── datasources/
│   ├── message_api.dart (Retrofit)
│   ├── message_local_datasource.dart (Hive)
│   └── websocket_client.dart (WebSocket)
└── repositories/message_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/messaging/presentation/
├── bloc/
│   ├── conversation_list_bloc.dart
│   ├── chat_bloc.dart
│   └── websocket_bloc.dart
├── pages/
│   ├── conversations_page.dart
│   └── chat_page.dart
└── widgets/
    ├── conversation_tile.dart
    ├── message_bubble.dart
    ├── message_input.dart
    └── typing_indicator.dart
```

**Test:** Conversation list shows, chat works, WebSocket real-time messaging ✅

---

### **Phase 4: Feature #3 - Wallet (Day 4 Morning)** 💰

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/wallet/domain/
├── entities/
│   ├── wallet.dart
│   ├── transaction.dart
│   └── token_balance.dart
├── repositories/wallet_repository.dart
└── usecases/
    ├── get_wallets.dart
    ├── get_transactions.dart
    └── refresh_wallet.dart
```

**Data Layer:**
```dart
lib/features/wallet/data/
├── models/
│   ├── wallet_model.dart (Freezed)
│   ├── transaction_model.dart (Freezed)
│   └── token_balance_model.dart (Freezed)
├── datasources/wallet_api.dart (Retrofit)
└── repositories/wallet_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/wallet/presentation/
├── bloc/
│   ├── wallet_bloc.dart
│   ├── wallet_event.dart
│   └── wallet_state.dart
├── pages/
│   ├── wallet_page.dart
│   └── transaction_history_page.dart
└── widgets/
    ├── wallet_card.dart
    ├── balance_display.dart
    └── transaction_tile.dart
```

**Test:** Shows SOL balance, token balances, transaction history ✅

---

### **Phase 5: Feature #4 - Payments (Day 4 Afternoon)** 💸

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/payments/domain/
├── entities/payment_request.dart
├── repositories/payment_repository.dart
└── usecases/
    ├── create_payment_request.dart
    ├── send_payment.dart
    ├── accept_payment.dart
    └── get_payment_history.dart
```

**Data Layer:**
```dart
lib/features/payments/data/
├── models/payment_request_model.dart (Freezed)
├── datasources/payment_api.dart (Retrofit)
└── repositories/payment_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/payments/presentation/
├── bloc/
│   ├── payment_bloc.dart
│   ├── payment_event.dart
│   └── payment_state.dart
├── pages/
│   ├── send_payment_page.dart
│   └── payment_history_page.dart
└── widgets/
    ├── payment_request_card.dart
    └── payment_amount_input.dart
```

**Integration:** Add payment button in chat, show payment messages ✅

**Test:** Send payment, request payment, view history ✅

---

### **Phase 6: Feature #5 - Media (Day 5 Morning)** 📸

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/media/domain/
├── entities/media.dart
├── repositories/media_repository.dart
└── usecases/
    ├── upload_image.dart
    ├── upload_video.dart
    ├── upload_file.dart
    └── upload_voice.dart
```

**Data Layer:**
```dart
lib/features/media/data/
├── models/media_model.dart (Freezed)
├── datasources/media_api.dart (Retrofit - multipart)
└── repositories/media_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/media/presentation/
├── bloc/
│   ├── media_bloc.dart
│   ├── media_event.dart
│   └── media_state.dart
└── widgets/
    ├── media_picker_button.dart
    ├── image_preview.dart
    ├── video_player_widget.dart
    └── upload_progress.dart
```

**Integration:** Add to message input, show media in chat ✅

**Test:** Upload image/video/file, display in chat ✅

---

### **Phase 7: Feature #6 - Groups (Day 5 Afternoon)** 👥

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/groups/domain/
├── entities/
│   ├── group.dart
│   ├── group_member.dart
│   └── group_settings.dart
├── repositories/group_repository.dart
└── usecases/
    ├── create_group.dart
    ├── get_group_details.dart
    ├── add_member.dart
    ├── remove_member.dart
    └── update_group.dart
```

**Data Layer:**
```dart
lib/features/groups/data/
├── models/
│   ├── group_model.dart (Freezed)
│   ├── group_member_model.dart (Freezed)
│   └── group_settings_model.dart (Freezed)
├── datasources/group_api.dart (Retrofit)
└── repositories/group_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/groups/presentation/
├── bloc/
│   ├── group_bloc.dart
│   ├── group_event.dart
│   └── group_state.dart
├── pages/
│   ├── create_group_page.dart
│   ├── group_details_page.dart
│   └── group_settings_page.dart
└── widgets/
    ├── member_tile.dart
    └── add_member_dialog.dart
```

**Test:** Create group, add members, send messages, manage group ✅

---

### **Phase 8: Feature #7 - Channels (Day 6 Morning)** 📢

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/channels/domain/
├── entities/
│   ├── channel.dart
│   ├── subscriber.dart
│   └── channel_admin.dart
├── repositories/channel_repository.dart
└── usecases/
    ├── create_channel.dart
    ├── get_public_channels.dart
    ├── subscribe_channel.dart
    └── post_to_channel.dart
```

**Data Layer:**
```dart
lib/features/channels/data/
├── models/
│   ├── channel_model.dart (Freezed)
│   └── subscriber_model.dart (Freezed)
├── datasources/channel_api.dart (Retrofit)
└── repositories/channel_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/channels/presentation/
├── bloc/
│   ├── channel_bloc.dart
│   ├── channel_event.dart
│   └── channel_state.dart
├── pages/
│   ├── create_channel_page.dart
│   ├── public_channels_page.dart
│   └── channel_details_page.dart
└── widgets/
    ├── channel_tile.dart
    └── subscriber_count.dart
```

**Test:** Create channel, subscribe, post message, view subscribers ✅

---

### **Phase 9: Feature #8 - Privacy (Day 6 Afternoon)** 🔒

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/privacy/domain/
├── entities/
│   ├── privacy_settings.dart
│   ├── blocked_user.dart
│   └── disappearing_config.dart
├── repositories/privacy_repository.dart
└── usecases/
    ├── get_privacy_settings.dart
    ├── update_privacy_settings.dart
    ├── block_user.dart
    └── enable_disappearing_messages.dart
```

**Data Layer:**
```dart
lib/features/privacy/data/
├── models/
│   ├── privacy_settings_model.dart (Freezed)
│   ├── blocked_user_model.dart (Freezed)
│   └── disappearing_config_model.dart (Freezed)
├── datasources/privacy_api.dart (Retrofit)
└── repositories/privacy_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/privacy/presentation/
├── bloc/
│   ├── privacy_bloc.dart
│   ├── privacy_event.dart
│   └── privacy_state.dart
├── pages/
│   ├── privacy_settings_page.dart
│   ├── blocked_users_page.dart
│   └── security_settings_page.dart
└── widgets/
    ├── visibility_selector.dart
    └── blocked_user_tile.dart
```

**Test:** Update settings, block user, enable disappearing messages ✅

---

### **Phase 10: Feature #9 - Status (Day 7 Morning)** 📱

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/status/domain/
├── entities/
│   ├── status.dart
│   └── status_view.dart
├── repositories/status_repository.dart
└── usecases/
    ├── create_status.dart
    ├── get_status_feed.dart
    ├── view_status.dart
    └── delete_status.dart
```

**Data Layer:**
```dart
lib/features/status/data/
├── models/
│   ├── status_model.dart (Freezed)
│   └── status_view_model.dart (Freezed)
├── datasources/status_api.dart (Retrofit)
└── repositories/status_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/status/presentation/
├── bloc/
│   ├── status_bloc.dart
│   ├── status_event.dart
│   └── status_state.dart
├── pages/
│   ├── create_status_page.dart
│   ├── status_feed_page.dart
│   └── status_viewer_page.dart
└── widgets/
    ├── status_ring.dart
    └── status_progress.dart
```

**Test:** Create status, view status feed, mark as viewed ✅

---

### **Phase 11: Feature #10 - Contacts (Day 7 Afternoon)** 👥

#### Domain → Data → Presentation

**Domain Layer:**
```dart
lib/features/contacts/domain/
├── entities/
│   ├── contact.dart
│   └── contact_invite.dart
├── repositories/contact_repository.dart
└── usecases/
    ├── add_contact.dart
    ├── get_contacts.dart
    ├── search_contacts.dart
    └── send_invite.dart
```

**Data Layer:**
```dart
lib/features/contacts/data/
├── models/
│   ├── contact_model.dart (Freezed)
│   └── contact_invite_model.dart (Freezed)
├── datasources/contact_api.dart (Retrofit)
└── repositories/contact_repository_impl.dart
```

**Presentation Layer:**
```dart
lib/features/contacts/presentation/
├── bloc/
│   ├── contact_bloc.dart
│   ├── contact_event.dart
│   └── contact_state.dart
├── pages/
│   ├── contacts_page.dart
│   ├── add_contact_page.dart
│   └── contact_invites_page.dart
└── widgets/
    ├── contact_tile.dart
    └── invite_card.dart
```

**Test:** Add contact, search contacts, send invite ✅

---

### **Phase 12: Polish & Deploy (Day 7 Evening)** ✨

1. **Offline Support** (Hive caching)
2. **Error Handling** (better messages, retry)
3. **Loading States** (shimmer, skeleton)
4. **UI Polish** (animations, dark mode)
5. **Testing** (test all 10 features)
6. **Deployment** (icons, splash, build APK/IPA)

---

## 📊 Complete Feature Checklist

- [ ] **Day 1 AM:** Foundation (DI, Router, Main)
- [ ] **Day 1 PM - Day 2:** Auth (complete)
- [ ] **Day 3:** Messaging (complete)
- [ ] **Day 4 AM:** Wallet (complete)
- [ ] **Day 4 PM:** Payments (complete)
- [ ] **Day 5 AM:** Media (complete)
- [ ] **Day 5 PM:** Groups (complete)
- [ ] **Day 6 AM:** Channels (complete)
- [ ] **Day 6 PM:** Privacy (complete)
- [ ] **Day 7 AM:** Status (complete)
- [ ] **Day 7 PM:** Contacts (complete)
- [ ] **Day 7 Evening:** Polish & Deploy

---

## 🎯 Benefits

✅ All 10 features covered
✅ Each feature complete before next
✅ Domain → Data → Presentation flow
✅ Testable at each step
✅ Maintainable & organized

Ready to start with **Phase 1 (Foundation)** completion? 🚀
