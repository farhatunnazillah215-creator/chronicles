# CHRONICLES — Rancangan Sistem

## 1. Analisis kebutuhan
- Peran: siswa dan guru (Game Master). Skala MVP: 30 siswa, 6 tim, 1 chapter serentak.
- Tiga nilai terpisah: XP (karakter), Poin Tim (kompetisi), Nilai Akademik (rapor).
- Risiko utama: kecurangan dari browser, satu siswa mendominasi, koneksi kelas tidak stabil, akurasi sejarah, data pribadi anak (UU PDP: siapkan persetujuan sekolah/orang tua).

## 2. Arsitektur
React SPA (Vercel) → Supabase: Auth (Google), Postgres + RLS, RPC, Realtime, Storage.
- Baca data lewat RLS. Semua yang bernilai (jawaban, skor, XP, status event) ditulis HANYA lewat fungsi RPC di server.
- Kunci jawaban di tabel terpisah yang tidak bisa dibaca siswa.
- Realtime: Presence (siapa online), Postgres Changes (status event, progres, skor), Broadcast (pengumuman sekilas; salinannya disimpan di tabel).
- Timer: server menyimpan ends_at; saat pause disimpan sisa detik. Klien hanya menampilkan.
- Putus koneksi: saat tersambung lagi, muat ulang state dari database.

## 3. Multiplayer, event, dan asesmen
Kelas → Event (chapter, misi, durasi, rubrik) → Tim + Peserta → Submission per siswa → skor.
- Misi individu: dikerjakan tiap siswa, masuk nilai individu.
- Misi tim: petunjuk dibagi per profesi; misi selesai hanya jika minimal 4 dari 5 anggota mengirim bagiannya (bisa diatur, agar siswa absen tidak mengunci tim).
- Nilai = pemahaman 35% + misi individu 25% + kontribusi 20% + analisis 20% (dapat diatur). Analisis dinilai guru dengan rubrik. Kecepatan tidak masuk nilai.
- Koreksi manual disimpan beserta nilai lama, nilai baru, dan alasan.

## 4. User flow
Siswa: Login Google → nama & kelas → avatar & profesi → kode room → lobi tim → guru Start → misi → refleksi → hasil pribadi.
Guru: Login Google → diaktifkan sebagai guru oleh admin → buat kelas → buat event → bagikan kode → atur tim → Start/Pause/pengumuman → nilai → ekspor Excel.

## 5. Halaman
/ (landing) · /onboarding · /siswa (dashboard, peta, arsip, jurnal) · /room/:code · /main/:eventId
/guru (ringkasan, kelas, event builder) · /guru/event/:id (GM live) · /guru/nilai

## 6. Struktur folder
src/lib (supabase, auth) · src/pages · nanti: src/features/{team,event,mission,score} · supabase/migrations

## 7. UI/UX
Tema "ruang peta": laut #0f2a3a, kertas peta #e8e4d4, kuningan #c79a3b, segel #9e3b2f. Judul IM Fell English, isi Source Sans 3.
Kartu misi seperti berkas arsip, profesi seperti kartu identitas penjelajah, peta sebagai navigasi utama. Animasi hanya sebagai respons aksi; mobile dulu.

## 8. Urutan MVP ("The Road to Independence")
1 Fondasi + auth (sekarang) · 2 dashboard, karakter, profesi · 3 kelas, tim, kode room · 4 event + GM · 5 mesin misi + konten · 6 realtime, timer, leaderboard · 7 investigasi, simulasi, arsip · 8 asesmen + Excel (exceljs) · 9 uji beban 30 pengguna, uji keamanan, deploy.
Phase 7–8 wajib selesai sebelum dipakai menilai. Tidak ada fitur inti yang dihapus.
Konten sejarah dan CP/TP/ATP harus diverifikasi guru terhadap dokumen resmi terbaru.

## 9. Dependensi
react, react-dom, react-router-dom, @supabase/supabase-js; dev: vite, typescript, tailwindcss 3. Alasan: SPA statis cukup (tidak butuh SSR) dan ringan untuk HP siswa.
