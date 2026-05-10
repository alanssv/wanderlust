# Voyage — Setup Guide

## Prerequisites
- Node.js 20+
- A Supabase project (free tier works)
- Optional: OpenAI or OpenRouter API key

---

## 1. Clone & Install

```bash
cd voyage
npm install
```

---

## 2. Environment Variables

```bash
cp .env.example .env.local
```

Fill in `.env.local`:

```
NEXT_PUBLIC_SUPABASE_URL=https://xxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...
OPENAI_API_KEY=sk-...          # Optional — app works without it (mock AI)
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

---

## 3. Supabase Setup

### 3a. Run the schema
In your Supabase dashboard → SQL Editor → paste the full contents of `schema.sql` → Run.

### 3b. Create storage buckets
In Supabase dashboard → Storage → New bucket:
- Name: `trip-photos`, Public: ✅
- Name: `avatars`, Public: ✅

Then in SQL Editor, run:
```sql
create policy "trip_photos_upload" on storage.objects
  for insert with check (bucket_id = 'trip-photos' and auth.role() = 'authenticated');
create policy "trip_photos_select" on storage.objects
  for select using (bucket_id = 'trip-photos');
create policy "avatars_upload" on storage.objects
  for insert with check (bucket_id = 'avatars' and auth.role() = 'authenticated');
create policy "avatars_select" on storage.objects
  for select using (bucket_id = 'avatars');
```

### 3c. Enable Google OAuth (optional)
Supabase dashboard → Authentication → Providers → Google → add your OAuth credentials.

### 3d. Enable Realtime
Supabase dashboard → Database → Replication → enable for tables:
- `activity_feed`
- `notifications`
- `trip_locations`

---

## 4. Run

```bash
npm run dev
```

Open http://localhost:3000

---

## 5. First Run

1. Sign up at `/signup`
2. Complete onboarding (username, travel style, currency)
3. You'll land on `/explore` — browse and save destinations
4. Go to `/trips` → create your first trip
5. Open the trip → add locations on the Map tab
6. Use `/ai` to chat and generate itineraries
7. Upload photos from the Photos tab

---

## AI Notes

- Without an API key, the AI uses a rich mock response (still looks great for demos)
- With `OPENAI_API_KEY`: uses gpt-4o-mini by default (set `AI_MODEL` to change)
- With `OPENROUTER_API_KEY`: uses any model via OpenRouter

---

## Tech Stack

| Layer | Tech |
|---|---|
| Framework | Next.js 15 App Router |
| Language | TypeScript |
| Styling | Tailwind CSS |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| Storage | Supabase Storage |
| Realtime | Supabase Realtime |
| State | Zustand |
| Data fetching | React Query |
| Animations | Framer Motion |
| Map | Leaflet + OpenStreetMap |
| Uploads | react-dropzone |
| AI | OpenAI / OpenRouter (streaming) |
