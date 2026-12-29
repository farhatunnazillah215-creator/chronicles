import { FormEvent, useState } from "react";
import { Navigate } from "react-router-dom";
import { supabase } from "../lib/supabase";
import { useAuth } from "../lib/auth";
export default function Home() {
  const { session, profile, loading, error, reload } = useAuth();
  const [name, setName] = useState("");
  const [grade, setGrade] = useState(10);
  const [msg, setMsg] = useState("");
  const [busy, setBusy] = useState(false);
  if (loading) return <p className="p-8">Membuka arsip…</p>;
  if (!session) return <Navigate to="/" replace />;
  const out = <button className="mt-8 underline" onClick={() => supabase!.auth.signOut()}>Keluar</button>;
  if (!profile) return <main className="p-8"><p>Profil gagal dimuat: {error}</p><button className="btn mt-4" onClick={reload}>Coba lagi</button><br />{out}</main>;
  async function save(e: FormEvent) {
    e.preventDefault(); setBusy(true);
    const res = await supabase!.from("profiles").update({ display_name: name.trim(), grade }).eq("id", profile!.id);
    setBusy(false);
    if (res.error) setMsg(res.error.message); else await reload();
  }
  const teacher = profile.role === "teacher";
  if (!teacher && !profile.display_name) return (
    <main className="mx-auto max-w-md p-8">
      <h1 className="mb-4 text-3xl">Daftarkan penjelajah</h1>
      <form onSubmit={save} className="space-y-4">
        <label className="block">Nama panggilan<input className="field" required minLength={2} maxLength={40} value={name} onChange={e => setName(e.target.value)} /></label>
        <label className="block">Kelas<select className="field" value={grade} onChange={e => setGrade(+e.target.value)}><option value={10}>X</option><option value={11}>XI</option><option value={12}>XII</option></select></label>
        <button className="btn" disabled={busy}>Simpan profil</button>
      </form>
      {msg && <p role="alert">{msg}</p>}{out}
    </main>
  );
  return (
    <main className="mx-auto max-w-2xl p-8">
      <h1 className="text-4xl text-brass">{teacher ? "Ruang Game Master" : `Selamat datang, ${profile.display_name}`}</h1>
      <p className="mt-4">{teacher ? "Pengelolaan kelas dan event dibangun di Phase 3–4." : "Karakter dan profesi dibangun di Phase 2."}</p>
      {out}
    </main>
  );
}
