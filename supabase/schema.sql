-- ============================================================================
-- Susmitha's Homoeo Clinic - Complete Supabase PostgreSQL Schema & Seed Data
-- ============================================================================
-- Run this entire script once in your Supabase Dashboard -> SQL Editor.
-- It is 100% idempotent (safe to re-run) and configures:
--   1. All dynamic clinic content tables (zero hardcoded frontend data)
--   2. Patient submission tables (appointments & contact_messages)
--   3. Row Level Security (RLS) + explicit Data API grants for `anon` & `authenticated`
--   4. Proper indexes and CHECK constraints following Postgres best practices
-- ============================================================================

-- Ensure public schema usage for Supabase Data API roles
GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- ============================================================================
-- 1. CLINIC SETTINGS (Header, Footer, Timings, Contact Info, Media Paths)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.clinic_settings (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug text NOT NULL UNIQUE,
  clinic_name text NOT NULL,
  clinic_name_line1 text NOT NULL,
  clinic_name_line2 text NOT NULL,
  logo_tagline text NOT NULL,
  top_bar_tagline text NOT NULL,
  email text NOT NULL,
  phone text NOT NULL,
  whatsapp_number text NOT NULL,
  timings_short text NOT NULL,
  days_open text NOT NULL,
  days_short text NOT NULL,
  morning_hours text NOT NULL,
  evening_hours text NOT NULL,
  closed_day text NOT NULL,
  address text NOT NULL,
  map_directions_url text NOT NULL,
  map_latitude double precision NOT NULL DEFAULT 16.501565,
  map_longitude double precision NOT NULL DEFAULT 80.6710282,
  map_zoom integer NOT NULL DEFAULT 18,
  map_image_url text NOT NULL,
  globules_image_url text NOT NULL,
  bottles_trio_image_url text NOT NULL,
  online_consult_image_url text NOT NULL,
  copyright_text text NOT NULL,
  developer_credit text NOT NULL,
  footer_tagline text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Ensure map coordinates exist even if clinic_settings was created earlier
ALTER TABLE public.clinic_settings
  ADD COLUMN IF NOT EXISTS map_latitude double precision NOT NULL DEFAULT 16.501565,
  ADD COLUMN IF NOT EXISTS map_longitude double precision NOT NULL DEFAULT 80.6710282,
  ADD COLUMN IF NOT EXISTS map_zoom integer NOT NULL DEFAULT 18;

-- ============================================================================
-- 2. DOCTOR PROFILE (Dr. Ch.L.S. Susmitha details, bio, quote, highlights)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.doctor_profile (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug text NOT NULL UNIQUE,
  full_name text NOT NULL,
  display_heading_prefix text NOT NULL,
  display_heading_highlight text NOT NULL,
  qualifications text NOT NULL,
  registration_no text NOT NULL,
  role_title text NOT NULL,
  hero_subtitle text NOT NULL,
  short_bio text NOT NULL,
  quote text NOT NULL,
  badge_text text NOT NULL,
  portrait_url text NOT NULL,
  desk_photo_url text NOT NULL,
  approach_highlights jsonb NOT NULL DEFAULT '[]'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================================
-- 3. TREATMENTS & CONDITIONS (8 Categories for Home, Treatments, Contact, Footer)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.treatments (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug text NOT NULL UNIQUE,
  title text NOT NULL,
  short_title text NOT NULL,
  icon_key text NOT NULL,
  icon_bg_hex text NOT NULL,
  icon_color_hex text NOT NULL,
  home_conditions jsonb NOT NULL DEFAULT '[]'::jsonb,
  detailed_conditions jsonb NOT NULL DEFAULT '[]'::jsonb,
  description text NOT NULL,
  image_url text NOT NULL,
  show_in_footer boolean NOT NULL DEFAULT true,
  display_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_treatments_active_order
  ON public.treatments (display_order)
  WHERE is_active = true;

-- ============================================================================
-- 4. SITE HIGHLIGHTS (Trust Strip, Hero Badges, Why Homoeopathy, Why Choose Us)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.site_highlights (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  section_key text NOT NULL,
  slug text NOT NULL UNIQUE,
  title text NOT NULL,
  subtitle text NOT NULL,
  icon_key text NOT NULL,
  display_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true
);

CREATE INDEX IF NOT EXISTS idx_site_highlights_section_order
  ON public.site_highlights (section_key, display_order)
  WHERE is_active = true;

-- ============================================================================
-- 5. CLINIC TIMINGS (Weekly Schedule for Timings Page)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.clinic_timings (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  day_name text NOT NULL UNIQUE,
  morning_slot text NOT NULL,
  evening_slot text NOT NULL,
  is_open boolean NOT NULL DEFAULT true,
  notes text,
  display_order integer NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_clinic_timings_order
  ON public.clinic_timings (display_order);

-- ============================================================================
-- 6. PAGE CONTENTS (Dynamic Hero Copy, Titles, Descriptions per Page)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.page_contents (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  page_key text NOT NULL UNIQUE,
  badge_text text NOT NULL,
  title_line1 text NOT NULL,
  title_line2 text NOT NULL,
  subtitle text NOT NULL,
  description text NOT NULL,
  extra jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================================
-- 7. APPOINTMENTS (Submitted from Book Appointment Page)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.appointments (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name text NOT NULL CHECK (char_length(trim(full_name)) >= 2),
  phone_number text NOT NULL CHECK (char_length(trim(phone_number)) >= 8),
  age integer NOT NULL CHECK (age >= 0 AND age <= 130),
  health_problem text NOT NULL CHECK (char_length(trim(health_problem)) >= 2),
  problem_description text NOT NULL CHECK (char_length(trim(problem_description)) >= 3),
  preferred_date date NOT NULL,
  preferred_time text NOT NULL CHECK (preferred_time IN ('Morning', 'Evening')),
  visit_type text NOT NULL CHECK (visit_type IN ('Online Consultation', 'Clinic Visit')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_appointments_created_at
  ON public.appointments (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_appointments_preferred_date
  ON public.appointments (preferred_date, preferred_time);

-- ============================================================================
-- 8. CONTACT MESSAGES (Submitted from Contact Page "Send Us a Message")
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.contact_messages (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name text NOT NULL CHECK (char_length(trim(full_name)) >= 2),
  phone_number text NOT NULL CHECK (char_length(trim(phone_number)) >= 8),
  email text,
  treatment_category text,
  message text NOT NULL CHECK (char_length(trim(message)) >= 3),
  agreed_to_contact boolean NOT NULL DEFAULT true,
  status text NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'replied', 'resolved')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_contact_messages_created_at
  ON public.contact_messages (created_at DESC);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) & DATA API GRANTS
-- ============================================================================

-- Enable RLS on ALL public tables
ALTER TABLE public.clinic_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.doctor_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treatments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.site_highlights ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clinic_timings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.page_contents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_messages ENABLE ROW LEVEL SECURITY;

-- Grant explicit Data API table privileges
GRANT SELECT ON TABLE public.clinic_settings TO anon, authenticated;
GRANT SELECT ON TABLE public.doctor_profile TO anon, authenticated;
GRANT SELECT ON TABLE public.treatments TO anon, authenticated;
GRANT SELECT ON TABLE public.site_highlights TO anon, authenticated;
GRANT SELECT ON TABLE public.clinic_timings TO anon, authenticated;
GRANT SELECT ON TABLE public.page_contents TO anon, authenticated;

-- Public visitors can INSERT appointments & contact messages (no login needed),
-- while patient records remain private (no anon SELECT access).
GRANT INSERT ON TABLE public.appointments TO anon, authenticated;
GRANT SELECT, UPDATE ON TABLE public.appointments TO authenticated;

GRANT INSERT ON TABLE public.contact_messages TO anon, authenticated;
GRANT SELECT, UPDATE ON TABLE public.contact_messages TO authenticated;

-- Public read policies for clinic content tables
DROP POLICY IF EXISTS "Public read clinic_settings" ON public.clinic_settings;
CREATE POLICY "Public read clinic_settings"
  ON public.clinic_settings FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Public read doctor_profile" ON public.doctor_profile;
CREATE POLICY "Public read doctor_profile"
  ON public.doctor_profile FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Public read active treatments" ON public.treatments;
CREATE POLICY "Public read active treatments"
  ON public.treatments FOR SELECT
  TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS "Public read active site_highlights" ON public.site_highlights;
CREATE POLICY "Public read active site_highlights"
  ON public.site_highlights FOR SELECT
  TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS "Public read clinic_timings" ON public.clinic_timings;
CREATE POLICY "Public read clinic_timings"
  ON public.clinic_timings FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Public read page_contents" ON public.page_contents;
CREATE POLICY "Public read page_contents"
  ON public.page_contents FOR SELECT
  TO anon, authenticated
  USING (true);

-- Patient submission policies (INSERT allowed without login, validated by CHECK constraints)
DROP POLICY IF EXISTS "Public create appointments" ON public.appointments;
CREATE POLICY "Public create appointments"
  ON public.appointments FOR INSERT
  TO anon, authenticated
  WITH CHECK (status = 'pending');

DROP POLICY IF EXISTS "Public create contact_messages" ON public.contact_messages;
CREATE POLICY "Public create contact_messages"
  ON public.contact_messages FOR INSERT
  TO anon, authenticated
  WITH CHECK (status = 'new' AND agreed_to_contact = true);

-- ============================================================================
-- SEED DATA (Exact Content Matching Susmitha's Homoeo Clinic UI)
-- ============================================================================

INSERT INTO public.clinic_settings (
  slug, clinic_name, clinic_name_line1, clinic_name_line2, logo_tagline,
  top_bar_tagline, email, phone, whatsapp_number, timings_short,
  days_open, days_short, morning_hours, evening_hours, closed_day,
  address, map_directions_url, map_latitude, map_longitude, map_zoom,
  map_image_url, globules_image_url,
  bottles_trio_image_url, online_consult_image_url,
  copyright_text, developer_credit, footer_tagline
) VALUES (
  'default',
  'Susmitha''s Homoeo Clinic',
  'Susmitha''s',
  'Homoeo Clinic',
  'Natural Healing • Lasting Relief',
  'Homoeopathic Care for Acute & Chronic Complaints',
  'susmithahomoeopathy@gmail.com',
  '9493660325',
  '919493660325',
  'Mon - Sat : 11:00 AM - 1:30 PM & 4:30 PM - 7:30 PM',
  'Monday - Saturday',
  'Mon - Sat',
  '11:00 AM - 1:30 PM',
  '4:30 PM - 7:30 PM',
  'Sunday Closed',
  'Susmitha''s Homoeo Clinic — Homoeopathic Care for Acute & Chronic Complaints',
  'https://www.google.com/maps/place/Susmitha+homoeo+clinic/@16.5016062,80.6709358,21z/data=!4m6!3m5!1s0x3a35fb003ec49d73:0xf2d46f65cf5b1b12!8m2!3d16.501565!4d80.6710282!16s%2Fg%2F11wb7nx2v6?entry=ttu&g_ep=EgoyMDI2MTIxNi4wIKXMDSoASAFQAw%3D%3D',
  16.501565,
  80.6710282,
  18,
  'assets/images/clinic_map.jpg',
  'assets/images/homoeo_globules.jpg',
  'assets/images/homoeo_bottles_trio.jpg',
  'assets/images/online_consultation_video.jpg',
  '© 2025 Susmitha''s Homoeo Clinic. All Rights Reserved.',
  'Developed by Thirumani IT Solutions',
  'We treat all acute & chronic complaints'
)
ON CONFLICT (slug) DO UPDATE SET
  clinic_name = EXCLUDED.clinic_name,
  clinic_name_line1 = EXCLUDED.clinic_name_line1,
  clinic_name_line2 = EXCLUDED.clinic_name_line2,
  logo_tagline = EXCLUDED.logo_tagline,
  top_bar_tagline = EXCLUDED.top_bar_tagline,
  email = EXCLUDED.email,
  phone = EXCLUDED.phone,
  whatsapp_number = EXCLUDED.whatsapp_number,
  timings_short = EXCLUDED.timings_short,
  days_open = EXCLUDED.days_open,
  days_short = EXCLUDED.days_short,
  morning_hours = EXCLUDED.morning_hours,
  evening_hours = EXCLUDED.evening_hours,
  closed_day = EXCLUDED.closed_day,
  address = EXCLUDED.address,
  map_directions_url = EXCLUDED.map_directions_url,
  map_latitude = EXCLUDED.map_latitude,
  map_longitude = EXCLUDED.map_longitude,
  map_zoom = EXCLUDED.map_zoom,
  map_image_url = EXCLUDED.map_image_url,
  globules_image_url = EXCLUDED.globules_image_url,
  bottles_trio_image_url = EXCLUDED.bottles_trio_image_url,
  online_consult_image_url = EXCLUDED.online_consult_image_url,
  copyright_text = EXCLUDED.copyright_text,
  developer_credit = EXCLUDED.developer_credit,
  footer_tagline = EXCLUDED.footer_tagline,
  updated_at = now();

INSERT INTO public.doctor_profile (
  slug, full_name, display_heading_prefix, display_heading_highlight,
  qualifications, registration_no, role_title, hero_subtitle,
  short_bio, quote, badge_text, portrait_url, desk_photo_url, approach_highlights
) VALUES (
  'primary',
  'Dr.Ch.L.S. Susmitha',
  'Meet Dr. Ch.L.S.',
  'Susmitha',
  'B.H.M.S. (PG-FHPC)',
  '1600/H/2023',
  'Homoeopathic Consultant',
  'Homoeopathic Consultant dedicated to gentle, root-cause healing for acute & chronic complaints — treating the whole person, not just the symptoms.',
  'Dr.Ch.L.S. Susmitha, B.H.M.S. (PG-FHPC), is a qualified Homoeopathic Consultant at Susmitha''s Homoeo Clinic, committed to natural, safe and lasting recovery. Her practice focuses on listening carefully, understanding the individual, and prescribing homoeopathic medicines that address the root cause of illness while supporting the body''s natural healing ability.',
  'My goal is not just relief from symptoms, but lasting healing and improved quality of life for every patient.',
  'We treat all acute & chronic complaints',
  'assets/images/doctor_portrait.jpg',
  'assets/images/doctor_desk.jpg',
  '[
    {
      "icon": "graduation",
      "title": "Qualified & Registered",
      "subtitle": "B.H.M.S. (PG-FHPC)\nRegd No 1600/H/2023"
    },
    {
      "icon": "heart",
      "title": "Patient-Centred Care",
      "subtitle": "Listens, understands and treats the whole person"
    },
    {
      "icon": "leaf",
      "title": "Root-Cause Focus",
      "subtitle": "Long-term relief, not temporary suppression"
    },
    {
      "icon": "people",
      "title": "For All Ages",
      "subtitle": "Children, adults & elderly care"
    }
  ]'::jsonb
)
ON CONFLICT (slug) DO UPDATE SET
  full_name = EXCLUDED.full_name,
  display_heading_prefix = EXCLUDED.display_heading_prefix,
  display_heading_highlight = EXCLUDED.display_heading_highlight,
  qualifications = EXCLUDED.qualifications,
  registration_no = EXCLUDED.registration_no,
  role_title = EXCLUDED.role_title,
  hero_subtitle = EXCLUDED.hero_subtitle,
  short_bio = EXCLUDED.short_bio,
  quote = EXCLUDED.quote,
  badge_text = EXCLUDED.badge_text,
  portrait_url = EXCLUDED.portrait_url,
  desk_photo_url = EXCLUDED.desk_photo_url,
  approach_highlights = EXCLUDED.approach_highlights,
  updated_at = now();

INSERT INTO public.treatments (
  slug, title, short_title, icon_key, icon_bg_hex, icon_color_hex,
  home_conditions, detailed_conditions, description, image_url, show_in_footer, display_order
) VALUES
(
  'respiratory-problems',
  'Respiratory Problems',
  'Respiratory Problems',
  'lungs',
  '#E3F5F2',
  '#1E8C80',
  '["Cough", "Pneumonia", "Bronchitis", "Asthma", "Sinusitis"]'::jsonb,
  '["Cough", "Pneumonia", "Bronchitis", "Asthma", "Sinusitis", "Allergic Rhinitis", "Tonsillitis & Cold"]'::jsonb,
  'Gentle constitutional homoeopathic care for acute and chronic respiratory concerns including cough, asthma, bronchitis, sinusitis, and allergic rhinitis—reducing frequency and intensity naturally.',
  'assets/images/treat_respiratory.jpg',
  true,
  1
),
(
  'skin-problems',
  'Skin Problems',
  'Skin Problems',
  'skin',
  '#FDF0E6',
  '#D98245',
  '["Psoriasis", "Allergy", "Eczema", "Urticaria", "Pimples", "Acne"]'::jsonb,
  '["Psoriasis", "Allergy", "Eczema", "Urticaria", "Pimples", "Acne", "Fungal Infections", "Hair Fall & Dandruff"]'::jsonb,
  'Deep-acting internal remedies for chronic and recurring skin conditions such as psoriasis, eczema, urticaria, acne, fungal infections, and hair fall without harsh topical steroids.',
  'assets/images/treat_skin.jpg',
  true,
  2
),
(
  'digestive-problems',
  'Digestive Problems',
  'Digestive Problems',
  'digestive',
  '#E6F6EC',
  '#2D9966',
  '["Indigestion", "Gastric", "IBD", "IBS", "Piles", "Fissure", "Fistula"]'::jsonb,
  '["Indigestion", "Gastric", "IBD", "IBS", "Piles", "Fissure", "Fistula", "Acidity & Constipation"]'::jsonb,
  'Restoring gut balance and comfort for gastric troubles, IBS, IBD, acidity, constipation, piles, fissures, and fistulas through personalised homoeopathic medicines.',
  'assets/images/treat_digestive.jpg',
  true,
  3
),
(
  'joint-bone-problems',
  'Joint & Bone Problems',
  'Joint & Bone Problems',
  'joint',
  '#E8F1FB',
  '#4A7FC4',
  '["Arthritis", "Neck Pain", "Back Pain", "Knee Pain", "Spondylitis", "Gout", "Rheumatoid Arthritis"]'::jsonb,
  '["Arthritis", "Neck Pain", "Back Pain", "Knee Pain", "Spondylitis", "Gout", "Rheumatoid Arthritis", "Sciatica & Heel Pain"]'::jsonb,
  'Long-term relief from joint stiffness, inflammation, arthritis, spondylitis, gout, sciatica, and heel pain while supporting mobility and bone strength.',
  'assets/images/treat_joint.jpg',
  true,
  4
),
(
  'childrens-health',
  'Children''s Health Problems',
  'Children''s Health',
  'children',
  '#FCEBF1',
  '#D16B8A',
  '["Cold", "Diarrhea", "Long-term Cough", "Fever", "Tonsillitis", "Adenoids", "ADHD"]'::jsonb,
  '["Cold", "Diarrhea", "Long-term Cough", "Fever", "Tonsillitis", "Adenoids", "ADHD", "Low Immunity & Growth"]'::jsonb,
  'Sweet, safe, child-friendly remedies that build natural immunity and gently treat recurrent colds, tonsillitis, adenoids, fevers, and developmental concerns.',
  'assets/images/treat_children.jpg',
  true,
  5
),
(
  'thyroid-diabetes',
  'Thyroid & Diabetes',
  'Thyroid & Diabetes',
  'thyroid',
  '#F1ECFB',
  '#7B5CC4',
  '["Hyperthyroidism", "Hypothyroidism", "Diabetes"]'::jsonb,
  '["Hyperthyroidism", "Hypothyroidism", "Diabetes", "PCOD-related Thyroid Issues", "Weight Management"]'::jsonb,
  'Holistic endocrine and metabolic support for hypothyroidism, hyperthyroidism, diabetes care, and hormonal balance alongside lifestyle guidance.',
  'assets/images/treat_thyroid.jpg',
  true,
  6
),
(
  'womens-health',
  'Women''s Health Problems',
  'Women''s Health',
  'women',
  '#FDEAF2',
  '#C85086',
  '["Menstrual Problems", "DUB", "PCOD", "Fibroids", "Ovarian Cysts (CYSTS)", "Leucorrhea"]'::jsonb,
  '["Menstrual Problems", "DUB", "PCOD", "Fibroids", "Ovarian Cysts (CYSTS)", "Leucorrhoea", "Menopause Care"]'::jsonb,
  'Compassionate, hormone-safe homoeopathic care for PCOD, fibroids, ovarian cysts, irregular or painful cycles, leucorrhoea, and menopause transitions.',
  'assets/images/treat_women.jpg',
  true,
  7
),
(
  'other-health-problems',
  'Other Health Problems',
  'Other Problems',
  'other',
  '#E5F5F4',
  '#1F8B82',
  '["Varicose Veins", "Kidney Stones"]'::jsonb,
  '["Varicose Veins", "Kidney Stones", "Migraine & Headache", "Allergies", "Weak Immunity"]'::jsonb,
  'Targeted constitutional treatments for kidney stones, varicose veins, chronic migraines, systemic allergies, and overall immunity strengthening.',
  'assets/images/treat_other.jpg',
  true,
  8
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  short_title = EXCLUDED.short_title,
  icon_key = EXCLUDED.icon_key,
  icon_bg_hex = EXCLUDED.icon_bg_hex,
  icon_color_hex = EXCLUDED.icon_color_hex,
  home_conditions = EXCLUDED.home_conditions,
  detailed_conditions = EXCLUDED.detailed_conditions,
  description = EXCLUDED.description,
  image_url = EXCLUDED.image_url,
  show_in_footer = EXCLUDED.show_in_footer,
  display_order = EXCLUDED.display_order;

INSERT INTO public.site_highlights (section_key, slug, title, subtitle, icon_key, display_order) VALUES
-- Hero Mini Badges (3 or 4 items)
('hero_badges', 'hero-natural', 'Natural & Safe', 'No Side Effects', 'shield_leaf', 1),
('hero_badges', 'hero-holistic', 'Holistic Treatment', 'For All Ages', 'heart', 2),
('hero_badges', 'hero-personalised', 'Personalised Care', 'Root-Cause Focus', 'shield_check', 3),
('hero_badges', 'hero-trusted', 'Trusted Care', 'Gentle Healing', 'stethoscope', 4),

-- Full-width Teal Trust Strip (4 items)
('trust_strip', 'strip-safe', 'Safe & Natural', 'Gentle Healing', 'lotus', 1),
('trust_strip', 'strip-ages', 'For All Age Groups', 'Children to Adults', 'people', 2),
('trust_strip', 'strip-root', 'Treats Root Cause', 'Long-Term Relief', 'leaf', 3),
('trust_strip', 'strip-online', 'Online Consultation', 'Care From Anywhere', 'video', 4),

-- Home & Treatments "Healing That Goes Deeper" 4 points
('why_homoeopathy_home', 'why-home-1', 'Natural & Safe', 'No harmful side effects', 'check_circle', 1),
('why_homoeopathy_home', 'why-home-2', 'Suitable for All Ages', 'Children, adults & elderly', 'check_circle', 2),
('why_homoeopathy_home', 'why-home-3', 'Personalised Medicine', 'Tailored to each individual', 'check_circle', 3),
('why_homoeopathy_home', 'why-home-4', 'Long-Term Results', 'Relief that lasts', 'check_circle', 4),

-- About Doctor "What is Homoeopathy?" 4 points
('what_is_homoeopathy', 'what-1', 'Natural & Safe', 'No harmful side effects', 'leaf', 1),
('what_is_homoeopathy', 'what-2', 'Root-Cause Healing', 'Addresses the underlying cause', 'target', 2),
('what_is_homoeopathy', 'what-3', 'Individualised Medicine', 'Tailored to each person''s symptoms & constitution', 'person', 3),
('what_is_homoeopathy', 'what-4', 'Long-Term Wellness', 'Builds immunity and lasting balance', 'clock', 4),

-- About Doctor "Why Choose Susmitha's Homoeo Clinic" 4 cards
('why_choose_us', 'choose-1', 'Natural & Safe Treatment', 'Gentle medicines with no side effects, suitable for all ages.', 'lotus', 1),
('why_choose_us', 'choose-2', 'Personalised Care', 'Every prescription is tailored to you — your symptoms, history and lifestyle.', 'heart', 2),
('why_choose_us', 'choose-3', 'Root-Cause Focus', 'We aim for long-term healing, not just short-term symptom relief.', 'shield_check', 3),
('why_choose_us', 'choose-4', 'Trusted & Accessible', 'In-clinic and online consultation for children, adults & elderly.', 'people', 4),

-- Book Appointment 3 perks below doctor card
('booking_perks', 'perk-1', 'Quick Confirmation', 'On WhatsApp', 'shield_check', 1),
('booking_perks', 'perk-2', 'Online Consultation', 'Available', 'video', 2),
('booking_perks', 'perk-3', 'Care for All Ages', 'Children to Adults', 'heart', 3),

-- Contact Page Online Consultation 3 features
('online_consult_features', 'online-1', 'Video Consultation', 'Consult from home via secure video call', 'video', 1),
('online_consult_features', 'online-2', 'Phone / WhatsApp Consultation', 'Easy follow-ups & medicine guidance', 'phone', 2),
('online_consult_features', 'online-3', 'Simple & Convenient', 'Book, consult and get your medicines delivered as advised', 'chat', 3),

-- Why Homoeopathy Page "The Homoeopathic Approach" 4 principle cards
('homoeopathy_approach', 'approach-1', 'Treats the Root Cause', 'Identifies the underlying cause of illness instead of only suppressing symptoms for short-term comfort.', 'person', 1),
('homoeopathy_approach', 'approach-2', 'Gentle & Natural', 'Safe, diluted natural medicines with no harmful side effects or dependency, suitable for daily use.', 'leaf', 2),
('homoeopathy_approach', 'approach-3', 'Treats the Whole Person', 'Considers physical, mental and emotional health, lifestyle, habits and individual constitution.', 'heart', 3),
('homoeopathy_approach', 'approach-4', 'Boosts Natural Healing', 'Stimulates the body''s innate self-healing ability to restore balance and long-term wellness.', 'shield_leaf', 4)
ON CONFLICT (slug) DO UPDATE SET
  section_key = EXCLUDED.section_key,
  title = EXCLUDED.title,
  subtitle = EXCLUDED.subtitle,
  icon_key = EXCLUDED.icon_key,
  display_order = EXCLUDED.display_order;

INSERT INTO public.clinic_timings (day_name, morning_slot, evening_slot, is_open, notes, display_order) VALUES
('Monday',    '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 1),
('Tuesday',   '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 2),
('Wednesday', '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 3),
('Thursday',  '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 4),
('Friday',    '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 5),
('Saturday',  '11:00 AM - 1:30 PM', '4:30 PM - 7:30 PM', true,  'In-Clinic & Online Consultation', 6),
('Sunday',    'Closed',             'Closed',            false, 'Weekly Holiday (WhatsApp messages answered Monday)', 7)
ON CONFLICT (day_name) DO UPDATE SET
  morning_slot = EXCLUDED.morning_slot,
  evening_slot = EXCLUDED.evening_slot,
  is_open = EXCLUDED.is_open,
  notes = EXCLUDED.notes,
  display_order = EXCLUDED.display_order;

INSERT INTO public.page_contents (page_key, badge_text, title_line1, title_line2, subtitle, description, extra) VALUES
(
  'home',
  'TRUSTED HOMOEOPATHIC CARE',
  'Gentle Healing,',
  'Root-Cause Relief',
  'for Acute & Chronic Complaints',
  'Personalised homoeopathic treatment by Dr.Ch.L.S. Susmitha, B.H.M.S. (PG-FHPC), Homoeopathic Consultant — treating the whole person, not just the symptoms.',
  '{
    "treatments_eyebrow": "OUR TREATMENTS",
    "treatments_heading": "Conditions We Treat",
    "treatments_subheading": "Comprehensive homoeopathic care for a wide range of acute and chronic health concerns.",
    "why_eyebrow": "WHY HOMOEOPATHY?",
    "why_heading": "Healing That Goes Deeper",
    "why_description": "Homoeopathy addresses the underlying cause of illness and strengthens the body''s natural healing ability for lasting wellness."
  }'::jsonb
),
(
  'about',
  'ABOUT DOCTOR',
  'Meet Dr. Ch.L.S.',
  'Susmitha',
  'Homoeopathic Consultant',
  'Homoeopathic Consultant dedicated to gentle, root-cause healing for acute & chronic complaints — treating the whole person, not just the symptoms.',
  '{
    "approach_eyebrow": "MY APPROACH",
    "approach_heading": "About Dr. Susmitha",
    "homoeo_badge": "ABOUT HOMOEOPATHY",
    "homoeo_heading": "What is Homoeopathy?",
    "homoeo_description": "Homoeopathy is a natural system of medicine that treats the individual as a whole. It uses highly diluted, potentised remedies that stimulate the body''s own healing response — safe, gentle and without harmful side effects.",
    "why_choose_eyebrow": "WHY CHOOSE US",
    "why_choose_heading": "Why Choose Susmitha''s Homoeo Clinic"
  }'::jsonb
),
(
  'treatments',
  'OUR TREATMENTS',
  'Treatments',
  'Acute & Chronic',
  'Complaints',
  'Personalised homoeopathic care for a wide range of acute and chronic health concerns — treating the whole person, not just the symptoms.',
  '{
    "section_eyebrow": "WHAT WE TREAT",
    "section_heading": "Conditions We Treat",
    "section_subheading": "Comprehensive homoeopathic care for a wide range of acute and chronic health concerns.",
    "why_eyebrow": "WHY CHOOSE HOMOEOPATHY?",
    "why_heading": "Healing That Goes Deeper",
    "why_description": "Homoeopathy addresses the underlying cause of illness and strengthens the body''s natural healing ability for lasting wellness.",
    "cta_heading": "Not Sure What You Need?",
    "cta_description": "Talk to Dr.Ch.L.S. Susmitha and get personalised guidance for your health concern."
  }'::jsonb
),
(
  'why_homoeopathy',
  'WHY HOMOEOPATHY',
  'Why',
  'Homoeopathy?',
  'Healing That Treats the Root Cause, Not Just the Symptoms.',
  'A safe, natural and time-tested system of medicine that supports the body''s own healing ability — for lasting relief in acute and chronic complaints.',
  '{
    "approach_eyebrow": "THE HOMOEOPATHIC APPROACH",
    "approach_heading": "More Than Symptom Relief",
    "approach_highlight": "Root-Cause",
    "approach_subtitle": "Homoeopathy looks deeper — understanding you as a whole and supporting your natural vitality.",
    "conventional_title": "Conventional Symptom Care",
    "conventional_points": [
      "Often focuses on temporary symptom suppression",
      "May have side effects with long-term use",
      "Risk of recurrence of complaints",
      "Multiple medicines for multiple symptoms"
    ],
    "homoeo_way_title": "The Homoeopathy Way",
    "homoeo_way_points": [
      "Addresses root cause & underlying susceptibility",
      "Safe, natural & well-tolerated",
      "Aims for long-term, lasting relief",
      "One personalised remedy for the whole person"
    ],
    "who_eyebrow": "WHO IT HELPS",
    "who_heading": "Benefits for Everyone, Every Stage of Life",
    "who_subtitle": "From infants to elderly — homoeopathy is gentle enough for all.",
    "life_stages": [
      {
        "title": "Children",
        "icon": "children",
        "image": "assets/images/stage_children.jpg",
        "description": "Gentle, safe and effective for immunity, growth, allergies, cough, fever & behavioural concerns."
      },
      {
        "title": "Women",
        "icon": "women",
        "image": "assets/images/stage_women.jpg",
        "description": "Support for menstrual issues, PCOD, thyroid, skin, hair, fertility and overall hormonal balance."
      },
      {
        "title": "Adults",
        "icon": "person",
        "image": "assets/images/stage_adults.jpg",
        "description": "Relief in lifestyle disorders, digestive issues, stress, migraine, skin & respiratory complaints."
      },
      {
        "title": "Elderly",
        "icon": "people",
        "image": "assets/images/stage_elderly.jpg",
        "description": "Safe long-term care for joint pain, arthritis, chronic weakness and age-related complaints."
      }
    ],
    "acute_chronic_heading": "Homoeopathy for Acute & Chronic Complaints",
    "acute_title": "Acute Complaints",
    "acute_description": "Fever, cough, cold, pain, infections — quick, gentle relief when you need it.",
    "chronic_title": "Chronic Complaints",
    "chronic_description": "Asthma, skin, joint pain, digestive, hormonal & lifestyle disorders — deep, long-term healing."
  }'::jsonb
),
(
  'timings',
  'CLINIC TIMINGS',
  'Clinic',
  'Timings',
  'Visit Us at a Time That Suits You',
  'Walk in for in-clinic consultation or connect online from the comfort of your home. We are here to care for you Monday to Saturday, with morning and evening sessions.',
  '{
    "section_eyebrow": "PLAN YOUR VISIT",
    "section_heading": "Our Clinic Timings",
    "section_subheading": "We offer convenient morning and evening sessions from Monday to Saturday.\nSundays we remain closed so we can continue learning and caring better.",
    "morning_features": [
      "In-Clinic Consultation",
      "Follow-up Visits",
      "All Age Groups Welcome"
    ],
    "evening_features": [
      "In-Clinic Consultation",
      "Online Consultation",
      "Follow-up & New Patients"
    ],
    "sunday_features": [
      "Clinic Closed",
      "Online Consultation Not Available",
      "For emergencies, please call or WhatsApp"
    ],
    "online_banner_title": "Online Consultation Available",
    "online_banner_desc": "Consult from anywhere — connect with Dr. Ch.L.S. Susmitha via call or WhatsApp. Same timings as clinic, personalised care at your doorstep.",
    "online_banner_points": [
      "Video / Phone Consultation",
      "Easy Prescription & Follow-up",
      "For All Age Groups"
    ]
  }'::jsonb
),
(
  'contact',
  'GET IN TOUCH',
  'We''re Here to',
  'Help You Heal',
  'Reach out to us',
  'Have a question about your health or want to book a consultation? Reach out to us — we usually respond within a few hours on WhatsApp.',
  '{
    "form_heading": "Send Us a Message",
    "form_subheading": "Fill the form and we will get back to you shortly.",
    "online_heading": "Online Consultation",
    "online_subheading": "Care from anywhere, at your comfort."
  }'::jsonb
),
(
  'book_appointment',
  'BOOK APPOINTMENT',
  'Book Your',
  'Appointment',
  'Visit us in clinic or consult online.',
  'Take the first step towards gentle, root-cause healing. Fill the form and confirm instantly on WhatsApp — we will get back to you shortly.',
  '{
    "form_heading": "Book an Appointment",
    "form_subheading": "Visit us in clinic or consult online.",
    "redirect_note": "You will be redirected to WhatsApp to confirm your appointment."
  }'::jsonb
)
ON CONFLICT (page_key) DO UPDATE SET
  badge_text = EXCLUDED.badge_text,
  title_line1 = EXCLUDED.title_line1,
  title_line2 = EXCLUDED.title_line2,
  subtitle = EXCLUDED.subtitle,
  description = EXCLUDED.description,
  extra = EXCLUDED.extra,
  updated_at = now();
