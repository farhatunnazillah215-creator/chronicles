# CHRONICLES — Phase 1
Butuh Node.js 20+.
1. Buat proyek di supabase.com, jalankan `supabase/migrations/001_init.sql` di SQL Editor.
2. Google Cloud Console: buat OAuth Client (Web); redirect URI = callback URL yang tampil di Supabase > Authentication > Providers > Google. Tempel Client ID dan Secret di sana (jangan di frontend).
3. Supabase > Authentication > URL Configuration: tambahkan http://localhost:5173 (dan domain Vercel nanti).
4. Salin `.env.example` ke `.env.local`, isi URL dan anon/publishable key.
5. `npm install` lalu `npm run dev`. Cek build: `npm run build`.

Jadikan akun guru (SQL Editor, setelah login sekali):
`update profiles set role='teacher' where id=(select id from auth.users where email='guru@sekolah.sch.id');`

## Uji Phase 1
- Login membuat baris di `profiles` dengan role student.
- Nama dan kelas tetap ada setelah halaman dimuat ulang.
- Mengubah `role` dari browser ditolak.
