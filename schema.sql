-- ============================================================
-- VOYAGE — Complete Database Schema
-- ============================================================

-- Enable required extensions
create extension if not exists "uuid-ossp";
create extension if not exists "pg_trgm";

-- ============================================================
-- PROFILES
-- ============================================================
create table public.profiles (
  id            uuid primary key references auth.users(id) on delete cascade,
  username      text unique,
  full_name     text,
  avatar_url    text,
  bio           text,
  location      text,
  website       text,
  plan          text not null default 'free' check (plan in ('free','pro','team')),
  onboarded     boolean not null default false,
  travel_style  text[],
  preferred_currency text not null default 'USD',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ============================================================
-- TRIPS
-- ============================================================
create table public.trips (
  id            uuid primary key default uuid_generate_v4(),
  owner_id      uuid not null references public.profiles(id) on delete cascade,
  title         text not null,
  description   text,
  destination   text,
  cover_url     text,
  start_date    date,
  end_date      date,
  status        text not null default 'planning' check (status in ('planning','upcoming','active','completed','cancelled')),
  visibility    text not null default 'private' check (visibility in ('private','shared','public')),
  budget_total  numeric(12,2),
  budget_currency text not null default 'USD',
  tags          text[],
  meta          jsonb default '{}',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ============================================================
-- TRIP MEMBERS
-- ============================================================
create table public.trip_members (
  id        uuid primary key default uuid_generate_v4(),
  trip_id   uuid not null references public.trips(id) on delete cascade,
  user_id   uuid not null references public.profiles(id) on delete cascade,
  role      text not null default 'viewer' check (role in ('owner','editor','viewer')),
  joined_at timestamptz not null default now(),
  unique(trip_id, user_id)
);

-- ============================================================
-- TRIP LOCATIONS
-- ============================================================
create table public.trip_locations (
  id          uuid primary key default uuid_generate_v4(),
  trip_id     uuid not null references public.trips(id) on delete cascade,
  added_by    uuid not null references public.profiles(id),
  name        text not null,
  description text,
  address     text,
  lat         double precision not null,
  lng         double precision not null,
  category    text default 'place' check (category in ('place','restaurant','hotel','activity','transport','hidden_gem','other')),
  order_index integer not null default 0,
  visit_date  date,
  duration_minutes integer,
  cost        numeric(10,2),
  rating      integer check (rating between 1 and 5),
  notes       text,
  photos      text[],
  meta        jsonb default '{}',
  created_at  timestamptz not null default now()
);

-- ============================================================
-- TRIP NOTES
-- ============================================================
create table public.trip_notes (
  id         uuid primary key default uuid_generate_v4(),
  trip_id    uuid not null references public.trips(id) on delete cascade,
  author_id  uuid not null references public.profiles(id),
  content    text not null,
  title      text,
  pinned     boolean not null default false,
  color      text default 'default',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============================================================
-- TRIP PHOTOS
-- ============================================================
create table public.trip_photos (
  id           uuid primary key default uuid_generate_v4(),
  trip_id      uuid not null references public.trips(id) on delete cascade,
  uploader_id  uuid not null references public.profiles(id),
  location_id  uuid references public.trip_locations(id) on delete set null,
  storage_path text not null,
  url          text not null,
  thumbnail_url text,
  caption      text,
  taken_at     timestamptz,
  lat          double precision,
  lng          double precision,
  width        integer,
  height       integer,
  size_bytes   bigint,
  meta         jsonb default '{}',
  created_at   timestamptz not null default now()
);

-- ============================================================
-- TRIP EXPENSES
-- ============================================================
create table public.trip_expenses (
  id           uuid primary key default uuid_generate_v4(),
  trip_id      uuid not null references public.trips(id) on delete cascade,
  added_by     uuid not null references public.profiles(id),
  title        text not null,
  amount       numeric(10,2) not null,
  currency     text not null default 'USD',
  category     text default 'other' check (category in ('transport','accommodation','food','activity','shopping','health','other')),
  date         date not null default current_date,
  paid_by      uuid references public.profiles(id),
  split_with   uuid[],
  receipt_url  text,
  notes        text,
  created_at   timestamptz not null default now()
);

-- ============================================================
-- ITINERARY DAYS
-- ============================================================
create table public.trip_itinerary_days (
  id          uuid primary key default uuid_generate_v4(),
  trip_id     uuid not null references public.trips(id) on delete cascade,
  day_number  integer not null,
  date        date,
  title       text,
  description text,
  theme       text,
  created_at  timestamptz not null default now(),
  unique(trip_id, day_number)
);

-- ============================================================
-- ITINERARY ITEMS
-- ============================================================
create table public.trip_itinerary_items (
  id          uuid primary key default uuid_generate_v4(),
  day_id      uuid not null references public.trip_itinerary_days(id) on delete cascade,
  trip_id     uuid not null references public.trips(id) on delete cascade,
  location_id uuid references public.trip_locations(id) on delete set null,
  title       text not null,
  description text,
  type        text default 'activity' check (type in ('activity','transport','meal','accommodation','free_time','other')),
  start_time  time,
  end_time    time,
  duration_minutes integer,
  cost        numeric(10,2),
  booking_ref text,
  status      text default 'planned' check (status in ('planned','confirmed','completed','cancelled')),
  order_index integer not null default 0,
  notes       text,
  created_at  timestamptz not null default now()
);

-- ============================================================
-- INSPIRATION BOARDS
-- ============================================================
create table public.inspiration_boards (
  id          uuid primary key default uuid_generate_v4(),
  owner_id    uuid not null references public.profiles(id) on delete cascade,
  title       text not null,
  description text,
  cover_url   text,
  is_public   boolean not null default false,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ============================================================
-- INSPIRATION ITEMS
-- ============================================================
create table public.inspiration_items (
  id           uuid primary key default uuid_generate_v4(),
  board_id     uuid not null references public.inspiration_boards(id) on delete cascade,
  owner_id     uuid not null references public.profiles(id) on delete cascade,
  type         text not null default 'destination' check (type in ('destination','place','photo','note','link','ai_suggestion')),
  title        text not null,
  description  text,
  image_url    text,
  link_url     text,
  destination  text,
  lat          double precision,
  lng          double precision,
  tags         text[],
  meta         jsonb default '{}',
  order_index  integer not null default 0,
  created_at   timestamptz not null default now()
);

-- ============================================================
-- NOTIFICATIONS
-- ============================================================
create table public.notifications (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  type        text not null check (type in ('trip_invite','trip_update','comment','mention','system','ai_suggestion')),
  title       text not null,
  body        text,
  data        jsonb default '{}',
  read        boolean not null default false,
  created_at  timestamptz not null default now()
);

-- ============================================================
-- ACTIVITY FEED
-- ============================================================
create table public.activity_feed (
  id          uuid primary key default uuid_generate_v4(),
  trip_id     uuid references public.trips(id) on delete cascade,
  user_id     uuid not null references public.profiles(id) on delete cascade,
  action      text not null check (action in (
    'trip_created','trip_updated','location_added','location_updated',
    'photo_uploaded','expense_added','note_added','member_joined',
    'itinerary_updated','ai_suggestion_saved'
  )),
  target_type text,
  target_id   uuid,
  meta        jsonb default '{}',
  created_at  timestamptz not null default now()
);

-- ============================================================
-- SAVED DESTINATIONS (for Explore page)
-- ============================================================
create table public.saved_destinations (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  destination text not null,
  image_url   text,
  country     text,
  lat         double precision,
  lng         double precision,
  tags        text[],
  notes       text,
  created_at  timestamptz not null default now(),
  unique(user_id, destination)
);

-- ============================================================
-- AI CONVERSATIONS
-- ============================================================
create table public.ai_conversations (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  trip_id     uuid references public.trips(id) on delete set null,
  title       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.ai_messages (
  id              uuid primary key default uuid_generate_v4(),
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  role            text not null check (role in ('user','assistant','system')),
  content         text not null,
  meta            jsonb default '{}',
  created_at      timestamptz not null default now()
);

-- ============================================================
-- INDEXES
-- ============================================================
create index idx_trips_owner on public.trips(owner_id);
create index idx_trips_status on public.trips(status);
create index idx_trip_members_trip on public.trip_members(trip_id);
create index idx_trip_members_user on public.trip_members(user_id);
create index idx_trip_locations_trip on public.trip_locations(trip_id);
create index idx_trip_locations_latlong on public.trip_locations(lat, lng);
create index idx_trip_photos_trip on public.trip_photos(trip_id);
create index idx_trip_expenses_trip on public.trip_expenses(trip_id);
create index idx_itinerary_days_trip on public.trip_itinerary_days(trip_id);
create index idx_itinerary_items_day on public.trip_itinerary_items(day_id);
create index idx_itinerary_items_trip on public.trip_itinerary_items(trip_id);
create index idx_notifications_user on public.notifications(user_id, read);
create index idx_activity_trip on public.activity_feed(trip_id);
create index idx_activity_user on public.activity_feed(user_id);
create index idx_saved_dest_user on public.saved_destinations(user_id);
create index idx_ai_conversations_user on public.ai_conversations(user_id);
create index idx_ai_messages_conv on public.ai_messages(conversation_id);
create index idx_inspiration_boards_owner on public.inspiration_boards(owner_id);
create index idx_profiles_username on public.profiles using gin(username gin_trgm_ops);

-- ============================================================
-- TRIGGERS
-- ============================================================

-- Auto-update updated_at
create or replace function public.handle_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.handle_updated_at();

create trigger trg_trips_updated_at
  before update on public.trips
  for each row execute function public.handle_updated_at();

create trigger trg_notes_updated_at
  before update on public.trip_notes
  for each row execute function public.handle_updated_at();

create trigger trg_boards_updated_at
  before update on public.inspiration_boards
  for each row execute function public.handle_updated_at();

create trigger trg_ai_conversations_updated_at
  before update on public.ai_conversations
  for each row execute function public.handle_updated_at();

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles(id, full_name, avatar_url)
  values (
    new.id,
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end;
$$;

create trigger trg_on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Auto-add owner to trip_members
create or replace function public.handle_new_trip()
returns trigger language plpgsql security definer as $$
begin
  insert into public.trip_members(trip_id, user_id, role)
  values (new.id, new.owner_id, 'owner');
  insert into public.activity_feed(trip_id, user_id, action, meta)
  values (new.id, new.owner_id, 'trip_created', jsonb_build_object('title', new.title));
  return new;
end;
$$;

create trigger trg_on_trip_created
  after insert on public.trips
  for each row execute function public.handle_new_trip();

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================

alter table public.profiles enable row level security;
alter table public.trips enable row level security;
alter table public.trip_members enable row level security;
alter table public.trip_locations enable row level security;
alter table public.trip_notes enable row level security;
alter table public.trip_photos enable row level security;
alter table public.trip_expenses enable row level security;
alter table public.trip_itinerary_days enable row level security;
alter table public.trip_itinerary_items enable row level security;
alter table public.inspiration_boards enable row level security;
alter table public.inspiration_items enable row level security;
alter table public.notifications enable row level security;
alter table public.activity_feed enable row level security;
alter table public.saved_destinations enable row level security;
alter table public.ai_conversations enable row level security;
alter table public.ai_messages enable row level security;

-- Profiles
create policy "profiles_select_all" on public.profiles for select using (true);
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id);

-- Trips: owner or member can see
create policy "trips_select" on public.trips for select using (
  owner_id = auth.uid() or
  visibility = 'public' or
  exists (select 1 from public.trip_members where trip_id = id and user_id = auth.uid())
);
create policy "trips_insert" on public.trips for insert with check (owner_id = auth.uid());
create policy "trips_update" on public.trips for update using (
  owner_id = auth.uid() or
  exists (select 1 from public.trip_members where trip_id = id and user_id = auth.uid() and role in ('owner','editor'))
);
create policy "trips_delete" on public.trips for delete using (owner_id = auth.uid());

-- Trip members
create policy "members_select" on public.trip_members for select using (
  user_id = auth.uid() or
  exists (select 1 from public.trips where id = trip_id and owner_id = auth.uid())
);
create policy "members_insert" on public.trip_members for insert with check (
  exists (select 1 from public.trips where id = trip_id and owner_id = auth.uid())
);
create policy "members_delete" on public.trip_members for delete using (
  user_id = auth.uid() or
  exists (select 1 from public.trips where id = trip_id and owner_id = auth.uid())
);

-- Helper: user is trip member
create or replace function public.is_trip_member(p_trip_id uuid)
returns boolean language sql security definer as $$
  select exists (
    select 1 from public.trip_members
    where trip_id = p_trip_id and user_id = auth.uid()
  );
$$;

-- Trip locations
create policy "locations_select" on public.trip_locations for select using (public.is_trip_member(trip_id));
create policy "locations_insert" on public.trip_locations for insert with check (public.is_trip_member(trip_id) and added_by = auth.uid());
create policy "locations_update" on public.trip_locations for update using (public.is_trip_member(trip_id));
create policy "locations_delete" on public.trip_locations for delete using (added_by = auth.uid() or exists (select 1 from public.trips where id = trip_id and owner_id = auth.uid()));

-- Trip notes
create policy "notes_select" on public.trip_notes for select using (public.is_trip_member(trip_id));
create policy "notes_insert" on public.trip_notes for insert with check (public.is_trip_member(trip_id) and author_id = auth.uid());
create policy "notes_update" on public.trip_notes for update using (author_id = auth.uid());
create policy "notes_delete" on public.trip_notes for delete using (author_id = auth.uid());

-- Trip photos
create policy "photos_select" on public.trip_photos for select using (public.is_trip_member(trip_id));
create policy "photos_insert" on public.trip_photos for insert with check (public.is_trip_member(trip_id) and uploader_id = auth.uid());
create policy "photos_delete" on public.trip_photos for delete using (uploader_id = auth.uid());

-- Trip expenses
create policy "expenses_select" on public.trip_expenses for select using (public.is_trip_member(trip_id));
create policy "expenses_insert" on public.trip_expenses for insert with check (public.is_trip_member(trip_id) and added_by = auth.uid());
create policy "expenses_update" on public.trip_expenses for update using (added_by = auth.uid());
create policy "expenses_delete" on public.trip_expenses for delete using (added_by = auth.uid());

-- Itinerary days
create policy "itin_days_select" on public.trip_itinerary_days for select using (public.is_trip_member(trip_id));
create policy "itin_days_insert" on public.trip_itinerary_days for insert with check (public.is_trip_member(trip_id));
create policy "itin_days_update" on public.trip_itinerary_days for update using (public.is_trip_member(trip_id));
create policy "itin_days_delete" on public.trip_itinerary_days for delete using (public.is_trip_member(trip_id));

-- Itinerary items
create policy "itin_items_select" on public.trip_itinerary_items for select using (public.is_trip_member(trip_id));
create policy "itin_items_insert" on public.trip_itinerary_items for insert with check (public.is_trip_member(trip_id));
create policy "itin_items_update" on public.trip_itinerary_items for update using (public.is_trip_member(trip_id));
create policy "itin_items_delete" on public.trip_itinerary_items for delete using (public.is_trip_member(trip_id));

-- Inspiration boards
create policy "boards_select" on public.inspiration_boards for select using (owner_id = auth.uid() or is_public = true);
create policy "boards_insert" on public.inspiration_boards for insert with check (owner_id = auth.uid());
create policy "boards_update" on public.inspiration_boards for update using (owner_id = auth.uid());
create policy "boards_delete" on public.inspiration_boards for delete using (owner_id = auth.uid());

-- Inspiration items
create policy "inspiration_items_select" on public.inspiration_items for select using (owner_id = auth.uid());
create policy "inspiration_items_insert" on public.inspiration_items for insert with check (owner_id = auth.uid());
create policy "inspiration_items_delete" on public.inspiration_items for delete using (owner_id = auth.uid());

-- Notifications
create policy "notif_select" on public.notifications for select using (user_id = auth.uid());
create policy "notif_update" on public.notifications for update using (user_id = auth.uid());

-- Activity feed
create policy "activity_select" on public.activity_feed for select using (
  user_id = auth.uid() or public.is_trip_member(trip_id)
);
create policy "activity_insert" on public.activity_feed for insert with check (user_id = auth.uid());

-- Saved destinations
create policy "saved_dest_select" on public.saved_destinations for select using (user_id = auth.uid());
create policy "saved_dest_insert" on public.saved_destinations for insert with check (user_id = auth.uid());
create policy "saved_dest_delete" on public.saved_destinations for delete using (user_id = auth.uid());

-- AI
create policy "ai_conv_select" on public.ai_conversations for select using (user_id = auth.uid());
create policy "ai_conv_insert" on public.ai_conversations for insert with check (user_id = auth.uid());
create policy "ai_conv_update" on public.ai_conversations for update using (user_id = auth.uid());
create policy "ai_msg_select" on public.ai_messages for select using (
  exists (select 1 from public.ai_conversations where id = conversation_id and user_id = auth.uid())
);
create policy "ai_msg_insert" on public.ai_messages for insert with check (
  exists (select 1 from public.ai_conversations where id = conversation_id and user_id = auth.uid())
);

-- Storage buckets (run after creating buckets in Supabase dashboard)
-- insert into storage.buckets (id, name, public) values ('trip-photos', 'trip-photos', true);
-- insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true);
-- create policy "trip_photos_upload" on storage.objects for insert with check (bucket_id = 'trip-photos' and auth.role() = 'authenticated');
-- create policy "trip_photos_select" on storage.objects for select using (bucket_id = 'trip-photos');
-- create policy "avatars_upload" on storage.objects for insert with check (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
-- create policy "avatars_select" on storage.objects for select using (bucket_id = 'avatars');
