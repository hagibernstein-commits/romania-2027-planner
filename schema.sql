-- ============================================================
-- מתכנן האטרקציות — טיול האחים ברנשטיין לרומניה 2027
-- מריצים את כל הקובץ הזה פעם אחת ב-Supabase → SQL Editor → Run.
-- בטוח להריץ שוב: הטבלאות נוצרות רק אם אינן קיימות,
-- והזריעה לא תשכפל שורות קיימות.
--
-- שימו לב לאבטחה: אין כאן התחברות אמיתית. הזהות היא בחירת שם
-- מתוך רשימה (כמו באתר המקורי), וכל מי שיש לו את הקישור יכול
-- לפעול בשם כל אחד מהאחים — להציע, לעשות לייק, להגיב ולתכנן.
-- זה מתאים לקישור משפחתי פרטי, לא לאתר ציבורי.
-- ============================================================

create table if not exists public.attractions (
  id             text primary key,
  name           text not null,
  category       text,
  effort         text,
  proposer       text,
  drive_min      integer,
  duration_hours numeric,
  price          text,
  note           text,
  url            text,
  image_url      text,
  maps_query     text,
  created_at     timestamptz not null default now()
);

create table if not exists public.likes (
  attraction_id text not null references public.attractions(id) on delete cascade,
  name          text not null,
  created_at    timestamptz not null default now(),
  primary key (attraction_id, name)
);

create table if not exists public.comments (
  id            bigint generated always as identity primary key,
  attraction_id text not null references public.attractions(id) on delete cascade,
  name          text not null,
  body          text not null check (char_length(body) between 1 and 500),
  created_at    timestamptz not null default now()
);

create table if not exists public.day_plan (
  day           date not null,
  attraction_id text not null references public.attractions(id) on delete cascade,
  created_at    timestamptz not null default now(),
  primary key (day, attraction_id)
);

-- ---------- הרשאות (RLS) ----------
-- קריאה, הוספה, עדכון ומחיקה פתוחים ל-anon (המפתח הציבורי שבאתר).
alter table public.attractions enable row level security;
alter table public.likes       enable row level security;
alter table public.comments    enable row level security;
alter table public.day_plan    enable row level security;

drop policy if exists "public read"   on public.attractions;
drop policy if exists "public insert" on public.attractions;
drop policy if exists "public update" on public.attractions;
drop policy if exists "public delete" on public.attractions;
create policy "public read"   on public.attractions for select to anon, authenticated using (true);
create policy "public insert" on public.attractions for insert to anon, authenticated with check (true);
create policy "public update" on public.attractions for update to anon, authenticated using (true) with check (true);
create policy "public delete" on public.attractions for delete to anon, authenticated using (true);

drop policy if exists "public read"   on public.likes;
drop policy if exists "public insert" on public.likes;
drop policy if exists "public update" on public.likes;
drop policy if exists "public delete" on public.likes;
create policy "public read"   on public.likes for select to anon, authenticated using (true);
create policy "public insert" on public.likes for insert to anon, authenticated with check (true);
create policy "public update" on public.likes for update to anon, authenticated using (true) with check (true);
create policy "public delete" on public.likes for delete to anon, authenticated using (true);

drop policy if exists "public read"   on public.comments;
drop policy if exists "public insert" on public.comments;
drop policy if exists "public update" on public.comments;
drop policy if exists "public delete" on public.comments;
create policy "public read"   on public.comments for select to anon, authenticated using (true);
create policy "public insert" on public.comments for insert to anon, authenticated with check (true);
create policy "public update" on public.comments for update to anon, authenticated using (true) with check (true);
create policy "public delete" on public.comments for delete to anon, authenticated using (true);

drop policy if exists "public read"   on public.day_plan;
drop policy if exists "public insert" on public.day_plan;
drop policy if exists "public update" on public.day_plan;
drop policy if exists "public delete" on public.day_plan;
create policy "public read"   on public.day_plan for select to anon, authenticated using (true);
create policy "public insert" on public.day_plan for insert to anon, authenticated with check (true);
create policy "public update" on public.day_plan for update to anon, authenticated using (true) with check (true);
create policy "public delete" on public.day_plan for delete to anon, authenticated using (true);

-- ---------- זריעת 8 האטרקציות ----------
insert into public.attractions
  (id, name, category, effort, proposer, drive_min, duration_hours, price, note, url, image_url, maps_query)
values
  ('atv-bran', 'טרקטורונים/ריינג''רים בבראן–מויאצ''ו', 'אקסטרים', 'בינוני', 'חגי', 8, 3,
   'מ־250 ליי לרכב', 'מסלולי שטח בהרים סביב בראן ומויאצ''ו, קרוב מאוד לווילה.',
   'https://www.atv-bran-moieciu.ro/',
   null,
   'ATV Bran Moieciu Romania'),
  ('rafting-buzau', 'רפטינג בנהר בוזאו (Green Adventure)', 'אקסטרים', 'בינוני', 'חגי', 140, 5,
   '250 ליי לאדם', 'המסלול הארוך ברומניה, עם מדריכים מוסמכים. יום מלא — הנסיעה ארוכה.',
   'https://www.greenadventure.ro/en/teambuilding/adventure-package/',
   null,
   'Green Adventure rafting Buzau Nehoiu'),
  ('zarnesti-gorge', 'ערוץ זרנשטי (Zărnești Gorge)', 'טבע', 'קל', 'חגי', 40, 2.5,
   '10 ליי לאדם', 'קניון צר בין קירות גיר אנכיים בפארק פיאטרה קראיולוי. הליכה קלה הלוך־חזור.',
   'https://pcrai.ro',
   'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Prapastiile_Zarnestilor.jpg/1280px-Prapastiile_Zarnestilor.jpg',
   'Prapastiile Zarnestilor'),
  ('transfagarasan', 'כביש טרנספגרשן ובלאה', 'טבע', 'קל', 'חגי', 150, null,
   'הכביש חינם', 'אחד הכבישים היפים בעולם, עד אגם בלאה בגובה 2,034 מ''. זה יום שלם של נסיעות — לא משלבים עם אטרקציה נוספת.',
   'https://balealac.ro',
   'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/RO_B_Transfagarasan_view_towards_the_north_from_Balea_Lake_1.jpg/1280px-RO_B_Transfagarasan_view_towards_the_north_from_Balea_Lake_1.jpg',
   'Balea Lake Transfagarasan'),
  ('bran-castle', 'טירת בראן', 'תרבות', 'קל', 'חגי', 3, null,
   '100 ליי לאדם', 'הטירה של דרקולה, שלוש דקות מהווילה. כדאי לקנות כרטיסים מראש באתר הרשמי.',
   'https://bran-castle.com/pages/plan-your-visit',
   'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Bran_Castle%2C_Romania_%285681216495%29.jpg/1280px-Bran_Castle%2C_Romania_%285681216495%29.jpg',
   'Bran Castle'),
  ('libearty', 'שמורת הדובים ליבארטי, זרנשטי', 'טבע', 'קל', 'חגי', 40, 2.5,
   'מ־95 ליי לאדם', 'סיור מודרך בבוקר בין דובים שניצלו. סגור בימי שני — לא לשבץ ליום שני.',
   'https://www.ampbears.ro/en/bear-sanctuary',
   'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/21/Libearty_Bear_Sanctuary_1230781.jpg/1280px-Libearty_Bear_Sanctuary_1230781.jpg',
   'Libearty Bear Sanctuary Zarnesti'),
  ('parc-aventura', 'פארק חבלים Parc Aventura בראשוב', 'אקסטרים', 'בינוני', 'חגי', 45, 2,
   '125 ליי לאדם', 'מסלולי חבלים ואומגות ביער ליד אגם נואה, בכל רמות הקושי.',
   'https://www.parc-aventura.ro/en/',
   null,
   'Parc Aventura Brasov'),
  ('seven-ladders', 'קניון שבעת הסולמות', 'טבע', 'בינוני', 'חגי', 50, 2.5,
   '25 ליי לאדם', 'מטפסים בסולמות מתכת לצד מפלים בקניון צר ליד בראשוב. להביא מזומן.',
   'https://canionul7scari.ro/',
   'https://upload.wikimedia.org/wikipedia/commons/6/69/Canionul_Sapte_Scari.jpg',
   'Canionul Sapte Scari')
on conflict (id) do nothing;

-- לייקים קיימים מהאתר המקורי: שעיה על טרקטורונים ורפטינג
insert into public.likes (attraction_id, name) values
  ('atv-bran', 'שעיה'),
  ('rafting-buzau', 'שעיה')
on conflict do nothing;

-- ---------- הגדרות תקציב וימי טיסה (משותפות) ----------
-- מריצים שוב את כל הקובץ כדי להוסיף את הטבלה הזו לפרויקט קיים.
-- עד אז האתר שומר את ההגדרות במכשיר בלבד ומציין זאת במפורש.
create table if not exists public.trip_settings (
  key        text primary key,
  value      jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.trip_settings enable row level security;
drop policy if exists "public read"   on public.trip_settings;
drop policy if exists "public insert" on public.trip_settings;
drop policy if exists "public update" on public.trip_settings;
drop policy if exists "public delete" on public.trip_settings;
create policy "public read"   on public.trip_settings for select to anon, authenticated using (true);
create policy "public insert" on public.trip_settings for insert to anon, authenticated with check (true);
create policy "public update" on public.trip_settings for update to anon, authenticated using (true) with check (true);
create policy "public delete" on public.trip_settings for delete to anon, authenticated using (true);

-- תיקוני זריעה: בלי תמונות גנריות של מקומות אחרים, וטרנספגרשאן = יום שלם
update public.attractions set image_url = null
 where id in ('atv-bran', 'rafting-buzau', 'parc-aventura');
update public.attractions
   set note = 'אחד הכבישים היפים בעולם, עד אגם בלאה בגובה 2,034 מ''. זה יום שלם של נסיעות — לא משלבים עם אטרקציה נוספת.'
 where id = 'transfagarasan';

update public.attractions set duration_hours = 2.5 where id = 'libearty';
