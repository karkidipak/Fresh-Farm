# FreshFarm Mobile App

**Tagline:** Fresh from Local Farms.  
**Slogan:** GROW LOCAL • EAT FRESH

FreshFarm is an agricultural marketplace connecting local farmers directly with customers for fresh vegetables, fruits, rice, grains, meat, eggs, dairy, and herbs.

---

## Technical Features

1. **Dual Role Marketplace:**
   - **Customer Mode:** Discover nearby farms, browse produce, category filtering, search, group buying, farm discovery map, freshness tracking, shopping cart, verified checkout, order tracking, and complaints/refund requests.
   - **Farmer Dashboard:** Revenue summary, active product management, harvest calendar, order fulfillment workflow, inventory stock alerts, and sales analytics charts (`fl_chart`).
   - **Admin Operations:** User management, complaint & refund approval portal.

2. **Freshness Tracking System:**
   - Real harvest timestamps, packaging logs, climate-controlled shipping tracking, and strict compliance avoiding fabricated sensor readings.

3. **Backend & Security:**
   - Supabase PostgreSQL schema with 22 relational tables, foreign key constraints, numeric precision for prices/quantities, and order-item historical price snapshots.
   - Row Level Security (RLS) policies protecting user profiles, farm records, orders, and complaints.
   - Supabase Edge Functions for server-side payment verification and stock deduction.

---

## Getting Started & Setup Instructions

### 1. Prerequisites
- Flutter SDK >= 3.13.0
- Dart SDK >= 3.0.0

### 2. Dependencies
Install dependencies:
```bash
flutter pub get
```

### 3. Supabase Setup
1. Create a project at [Supabase.com](https://supabase.com).
2. Go to **SQL Editor** in Supabase dashboard and run `supabase_schema.sql` to create database tables and constraints.
3. Next, run `supabase_rls_policies.sql` to enable Row Level Security and configure Storage Buckets.
4. Pass your Supabase URL & Anon Key via Dart environment variables or configure `lib/core/services/supabase_service.dart`:
```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```
*(Note: If no Supabase environment keys are provided, the app automatically runs in Local Demo Mode with pre-populated data!)*

---

## Testing & Quick Access Accounts

In **Demo Mode** or on the **Login Screen**, tap the quick access buttons:
- **Customer:** `customer@freshfarm.com` / `password123`
- **Farmer:** `farmer@freshfarm.com` / `password123`
- **Admin:** `admin@freshfarm.com` / `password123`

---

## Project Architecture

```
lib/
  main.dart
  app.dart
  core/
    constants/
      app_colors.dart
      app_constants.dart
    theme/
      app_theme.dart
    routing/
      app_router.dart
    services/
      supabase_service.dart
    utils/
      formatters.dart
  models/
    profile_model.dart
    farm_model.dart
    product_model.dart
    cart_model.dart
    order_model.dart
    harvest_schedule_model.dart
    review_model.dart
    group_purchase_model.dart
    complaint_model.dart
    notification_model.dart
  providers/
    auth_provider.dart
    farm_provider.dart
    product_provider.dart
    cart_provider.dart
    order_provider.dart
    harvest_provider.dart
    group_buying_provider.dart
    complaint_provider.dart
    notification_provider.dart
  repositories/
    auth_repository.dart
    farm_repository.dart
    product_repository.dart
    order_repository.dart
    harvest_repository.dart
    mock_data.dart
  features/
    onboarding/
    authentication/
    customer/
    farmer/
    admin/
    notifications/
  widgets/
    product_card.dart
    farm_card.dart
```

---

## Build & Deployment

### Android APK Build
```bash
flutter build apk --release
```

### iOS App Build
```bash
flutter build ios --release
```
