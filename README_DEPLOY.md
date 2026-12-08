# AL AMAL TRAVEL & TOURISM — Production Deployment Guide

## 1. Setup Supabase (Free Tier takes ~3 minutes)
1. Go to https://supabase.com and create a new project.
2. Open **SQL Editor -> New Query**, paste the entire contents of `supabase_schema.sql`, and click **Run**.
3. Go to **Authentication -> Providers -> Email** and ensure Email sign-in is enabled.
4. Go to **Project Settings -> API** and copy:
   - **Project URL** (e.g. `https://xyzcompany.supabase.co`)
   - **anon / public key**
5. Create your Admin user:
   - Sign up on the website using your admin email.
   - In Supabase **SQL Editor**, run:
     ```sql
     update public.profiles set role = 'admin' where email = 'alamal.officials@gmail.com';
     ```

## 2. Connect Your Website to Supabase
- **Option A (Permanent in code):** Open `index.html`, find `SUPABASE_CONFIG` near the top of `<script>`, and paste your `url` and `anonKey`.
- **Option B (Via Admin Panel):** Open the website -> click **Admin Panel** -> **Supabase Config** tab -> paste your URL & Anon Key -> Save.

## 3. Publish Live (Vercel / Netlify / cPanel)
- **Netlify Drop:** Drag and drop the folder containing `index.html` onto https://app.netlify.com/drop
- **Vercel:** Run `npx vercel --prod` inside this folder.
- **cPanel / Shared Hosting:** Upload `index.html` to `public_html/`.
