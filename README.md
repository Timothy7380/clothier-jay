# Clothier Jay Shop

Mobile ordering site for [@clothier_jay](https://www.instagram.com/clothier_jay/). Customers browse, add pieces to a bag, and send the order to Jay on WhatsApp.

- `index.html` — the shop
- `admin.html` — owner admin: edit prices, photos, sizes, sold-out, add/delete pieces, delivery fees
- `config.js` — Supabase project URL + anon key
- `supabase/schema.sql` — run once in the Supabase SQL Editor

## Admin login
Phone number + password (no email). Only numbers listed in the `admins` table can create a login.
To add another admin: `insert into public.admins (phone) values ('234XXXXXXXXXX');`

Before the first login, in Supabase turn off **Authentication → Sign In / Providers → Email → Confirm email**.
