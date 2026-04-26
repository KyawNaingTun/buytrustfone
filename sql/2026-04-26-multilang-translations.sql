-- Multi-language support: seed translation data + RPC functions.
-- Schema (CREATE TABLE / CREATE INDEX / RLS) is assumed to be in place already.
-- Idempotent — safe to re-run.
--
-- Run in the Supabase SQL editor.

-- ─── 1. Languages ─────────────────────────────────────────────────────────────
insert into public.languages (code, name, is_default) values
  ('en', 'English', true),
  ('my', 'Burmese', false)
on conflict (code) do update set
  name       = excluded.name,
  is_default = excluded.is_default;

-- ─── 2. Category Translations ─────────────────────────────────────────────────
insert into public.category_translations (category_id, lang_code, name)
select id, 'en', 'Smartphone' from public.categories where slug = 'smartphone'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

insert into public.category_translations (category_id, lang_code, name)
select id, 'my', 'စမတ်ဖုန်း' from public.categories where slug = 'smartphone'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

insert into public.category_translations (category_id, lang_code, name)
select id, 'en', 'Tablet' from public.categories where slug = 'tablet'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

insert into public.category_translations (category_id, lang_code, name)
select id, 'my', 'တက်ဘလက်' from public.categories where slug = 'tablet'
on conflict (category_id, lang_code) do update set
  name = excluded.name, updated_at = now();

-- ─── 3. Brand Translations ────────────────────────────────────────────────────
-- Apple
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Apple' from public.brands where slug = 'apple'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Apple' from public.brands where slug = 'apple'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Samsung
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Samsung' from public.brands where slug = 'samsung'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Samsung' from public.brands where slug = 'samsung'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Google
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Google' from public.brands where slug = 'google'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Google' from public.brands where slug = 'google'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Xiaomi
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Xiaomi' from public.brands where slug = 'xiaomi'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Xiaomi' from public.brands where slug = 'xiaomi'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- OPPO
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'OPPO' from public.brands where slug = 'oppo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'OPPO' from public.brands where slug = 'oppo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Vivo
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Vivo' from public.brands where slug = 'vivo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Vivo' from public.brands where slug = 'vivo'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- OnePlus
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'OnePlus' from public.brands where slug = 'oneplus'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'OnePlus' from public.brands where slug = 'oneplus'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Huawei
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Huawei' from public.brands where slug = 'huawei'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Huawei' from public.brands where slug = 'huawei'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Realme
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Realme' from public.brands where slug = 'realme'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'Realme' from public.brands where slug = 'realme'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- Other
insert into public.brand_translations (brand_id, lang_code, name)
select id, 'en', 'Other' from public.brands where slug = 'other'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

insert into public.brand_translations (brand_id, lang_code, name)
select id, 'my', 'အခြား' from public.brands where slug = 'other'
on conflict (brand_id, lang_code) do update set name = excluded.name, updated_at = now();

-- ─── 4. Condition Translations ────────────────────────────────────────────────
-- New
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'New', 'Brand new, sealed in original packaging'
from public.conditions where slug = 'new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'အသစ်', 'မူလထုပ်ပိုးမှုတွင် အသစ်ဖြစ်သည်'
from public.conditions where slug = 'new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Like New
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Like New', 'Opened but barely used, no visible wear'
from public.conditions where slug = 'like_new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'အသစ်နှင့်တူ', 'ဖွင့်ထားသော်လည်း အသုံးနည်းသည်၊ မြင်ရသောပွန်းပဲ့မှုမရှိ'
from public.conditions where slug = 'like_new'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Good
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Good', 'Normal wear from regular use, fully functional'
from public.conditions where slug = 'good'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'ကောင်းသည်', 'ပုံမှန်အသုံးပြုမှုမှ ပွန်းပဲ့မှုများ၊ အပြည့်အဝအလုပ်လုပ်သည်'
from public.conditions where slug = 'good'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Fair
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Fair', 'Visible scratches or scuffs, works perfectly'
from public.conditions where slug = 'fair'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'သင့်တော်သည်', 'မြင်နိုင်သောဆေးကြောခြင်းများ၊ ကောင်းမွန်စွာအလုပ်လုပ်သည်'
from public.conditions where slug = 'fair'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- Poor
insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'en', 'Poor', 'Heavy wear or minor defects, functional'
from public.conditions where slug = 'poor'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

insert into public.condition_translations (condition_id, lang_code, name, description)
select id, 'my', 'မကောင်း', 'ပြင်းထန်သောပွန်းပဲ့မှု သို့မဟုတ် အနည်းငယ်ချို့ယွင်းချက်များ၊ အလုပ်လုပ်သည်'
from public.conditions where slug = 'poor'
on conflict (condition_id, lang_code) do update set
  name = excluded.name, description = excluded.description, updated_at = now();

-- ─── 5. RPC Functions (with English fallback) ─────────────────────────────────
create or replace function public.get_categories(lang text default 'en')
returns table (id uuid, slug text, name text, lang_code text) as $$
  select
    c.id,
    c.slug,
    coalesce(t_lang.name, t_en.name) as name,
    lang                              as lang_code
  from public.categories c
  left join public.category_translations t_lang
    on t_lang.category_id = c.id and t_lang.lang_code = lang
  left join public.category_translations t_en
    on t_en.category_id = c.id and t_en.lang_code = 'en'
  order by coalesce(t_lang.name, t_en.name);
$$ language sql stable;

create or replace function public.get_brands(lang text default 'en')
returns table (id uuid, slug text, name text, logo_url text, lang_code text) as $$
  select
    b.id,
    b.slug,
    coalesce(t_lang.name, t_en.name) as name,
    b.logo_url,
    lang                              as lang_code
  from public.brands b
  left join public.brand_translations t_lang
    on t_lang.brand_id = b.id and t_lang.lang_code = lang
  left join public.brand_translations t_en
    on t_en.brand_id = b.id and t_en.lang_code = 'en'
  order by coalesce(t_lang.name, t_en.name);
$$ language sql stable;

create or replace function public.get_conditions(lang text default 'en')
returns table (id uuid, slug text, name text, description text, sort int, lang_code text) as $$
  select
    c.id,
    c.slug,
    coalesce(t_lang.name,        t_en.name)        as name,
    coalesce(t_lang.description, t_en.description) as description,
    c.sort,
    lang                                            as lang_code
  from public.conditions c
  left join public.condition_translations t_lang
    on t_lang.condition_id = c.id and t_lang.lang_code = lang
  left join public.condition_translations t_en
    on t_en.condition_id = c.id and t_en.lang_code = 'en'
  order by c.sort;
$$ language sql stable;

-- ─── 6. Verification (run separately, paste results back) ─────────────────────
-- select * from public.get_categories('my');
-- select * from public.get_brands('my');
-- select * from public.get_conditions('my');
