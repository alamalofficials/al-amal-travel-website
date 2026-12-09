# AL AMAL TRAVEL & TOURISM v2 — Ready-to-Deploy Bundle

## 1. Run SQL in Supabase
Open Supabase -> SQL Editor -> New Query, paste `supabase_schema.sql`, and click **Run**.

## 2. Add Your Supabase Keys
Open `config.js` and paste your `supabaseUrl` and `supabaseAnonKey`.
(Both `index.html` and `admin.html` load `config.js` automatically.)

## 3. Deploy with Antigravity / Vercel
1. Unzip this folder into your project directory (replacing old files).
2. Run `npm install` (or let Vercel install `resend`).
3. Make sure `RESEND_API_KEY` is set in Vercel Environment Variables.
4. Run `npx vercel --prod` (and `git add . && git commit -m "v2 admin & promos" && git push`).

## 4. Access Your New Dedicated Admin Dashboard
Visit `https://your-site.vercel.app/admin.html` (or click **Admin Panel** in the top bar).
Sign in with your admin email (`Support@alamaltravel.com`).
