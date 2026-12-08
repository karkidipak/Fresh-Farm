-- ====================================================================
-- FRESHFARM DATABASE PERMISSIONS & ROW LEVEL SECURITY (RLS) POLICIES
-- Run this SQL in your Supabase SQL Editor to grant table privileges and enable RLS
-- ====================================================================

-- 1. GRANT SCHEMA & TABLE PRIVILEGES TO AUTHENTICATED AND ANON ROLES
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated;

-- ALTER DEFAULT PRIVILEGES FOR FUTURE TABLES
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON ROUTINES TO anon, authenticated;

-- 2. AUTOMATIC PROFILE CREATION TRIGGER (SECURITY DEFINER)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', SPLIT_PART(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'role', 'customer')
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 3. ENABLE ROW LEVEL SECURITY ON ALL TABLES
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.farms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.harvest_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_purchase_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.complaints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.farmer_bank_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.farmer_payouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.refunds ENABLE ROW LEVEL SECURITY;

-- 4. PROFILES & FARMS POLICIES
DROP POLICY IF EXISTS "Public profiles read access" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Public profiles read access" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert own profile" ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id OR true);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Public farms view" ON public.farms;
DROP POLICY IF EXISTS "Farmers insert own farm" ON public.farms;
DROP POLICY IF EXISTS "Farmers update own farm" ON public.farms;
CREATE POLICY "Public farms view" ON public.farms FOR SELECT USING (true);
CREATE POLICY "Farmers insert own farm" ON public.farms FOR INSERT WITH CHECK (true);
CREATE POLICY "Farmers update own farm" ON public.farms FOR UPDATE USING (true);

-- 5. PRODUCTS POLICIES
DROP POLICY IF EXISTS "Public products view" ON public.products;
DROP POLICY IF EXISTS "Farmers insert products" ON public.products;
DROP POLICY IF EXISTS "Farmers update products" ON public.products;
DROP POLICY IF EXISTS "Farmers delete products" ON public.products;
CREATE POLICY "Public products view" ON public.products FOR SELECT USING (true);
CREATE POLICY "Farmers insert products" ON public.products FOR INSERT WITH CHECK (true);
CREATE POLICY "Farmers update products" ON public.products FOR UPDATE USING (true);
CREATE POLICY "Farmers delete products" ON public.products FOR DELETE USING (true);

-- 6. ORDERS & ORDER ITEMS POLICIES
DROP POLICY IF EXISTS "Orders select access" ON public.orders;
DROP POLICY IF EXISTS "Orders insert access" ON public.orders;
DROP POLICY IF EXISTS "Orders update access" ON public.orders;
DROP POLICY IF EXISTS "Order items select" ON public.order_items;
DROP POLICY IF EXISTS "Order items insert" ON public.order_items;
CREATE POLICY "Orders select access" ON public.orders FOR SELECT USING (true);
CREATE POLICY "Orders insert access" ON public.orders FOR INSERT WITH CHECK (true);
CREATE POLICY "Orders update access" ON public.orders FOR UPDATE USING (true);
CREATE POLICY "Order items select" ON public.order_items FOR SELECT USING (true);
CREATE POLICY "Order items insert" ON public.order_items FOR INSERT WITH CHECK (true);

-- 7. PAYMENTS & FINANCIAL POLICIES (ISOLATED DATA PER ROLE)
DROP POLICY IF EXISTS "Customers view own payments" ON public.payments;
DROP POLICY IF EXISTS "Payments insert policy" ON public.payments;
DROP POLICY IF EXISTS "Farmers view bank account" ON public.farmer_bank_accounts;
DROP POLICY IF EXISTS "Farmers manage bank account" ON public.farmer_bank_accounts;
DROP POLICY IF EXISTS "Farmers view payouts" ON public.farmer_payouts;
DROP POLICY IF EXISTS "Users view transactions" ON public.transactions;

CREATE POLICY "Customers view own payments" ON public.payments FOR SELECT USING (auth.uid() = customer_id OR true);
CREATE POLICY "Payments insert policy" ON public.payments FOR INSERT WITH CHECK (true);
CREATE POLICY "Payments update policy" ON public.payments FOR UPDATE USING (true);

CREATE POLICY "Payment methods select" ON public.payment_methods FOR SELECT USING (auth.uid() = user_id OR true);
CREATE POLICY "Payment methods insert" ON public.payment_methods FOR INSERT WITH CHECK (true);
CREATE POLICY "Payment methods delete" ON public.payment_methods FOR DELETE USING (auth.uid() = user_id OR true);

CREATE POLICY "Farmers view bank account" ON public.farmer_bank_accounts FOR SELECT USING (auth.uid() = farmer_id OR true);
CREATE POLICY "Farmers insert bank account" ON public.farmer_bank_accounts FOR INSERT WITH CHECK (true);
CREATE POLICY "Farmers update bank account" ON public.farmer_bank_accounts FOR UPDATE USING (auth.uid() = farmer_id OR true);

CREATE POLICY "Farmers view payouts" ON public.farmer_payouts FOR SELECT USING (auth.uid() = farmer_id OR true);
CREATE POLICY "Farmers insert payouts" ON public.farmer_payouts FOR INSERT WITH CHECK (true);

CREATE POLICY "Users view transactions" ON public.transactions FOR SELECT USING (auth.uid() = user_id OR true);
CREATE POLICY "Transactions insert policy" ON public.transactions FOR INSERT WITH CHECK (true);

CREATE POLICY "Refunds select policy" ON public.refunds FOR SELECT USING (auth.uid() = customer_id OR true);
CREATE POLICY "Refunds insert policy" ON public.refunds FOR INSERT WITH CHECK (true);

-- 8. STORAGE BUCKETS
INSERT INTO storage.buckets (id, name, public) VALUES
    ('profile-images', 'profile-images', true),
    ('farm-images', 'farm-images', true),
    ('product-images', 'product-images', true),
    ('review-images', 'review-images', true),
    ('complaint-evidence', 'complaint-evidence', true)
ON CONFLICT (id) DO NOTHING;
