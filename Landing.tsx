import { useState } from "react";
import { Navigate } from "react-router-dom";
import { supabase } from "../lib/supabase";
import { useAuth } from "../lib/auth";
export default function Landing() {
  const { session } = useAuth();
  const [msg, setMsg] = useState("");
  if (session) return <Navigate to="/beranda" replace />;
  async function login() {
    const res = await supabase!.auth.signInWithOAuth({ provider: "google", options: { redirectTo: window.location.origin } });
    if (res.error) setMsg(res.error.message);
  }
  return (
    <main className="mx-auto max-w-2xl px-6 py-16">
      <h1 className="text-6xl text-brass">CHRONICLES</h1>
      <p className="mt-4 text-2xl">Jelajahi masa lalu. Ungkap kebenaran. Belajar lewat petualangan.</p>
      <p className="my-6">Bentuk tim, pilih profesimu, dan pecahkan misteri sejarah bersama teman sekelas.</p>
      {supabase ? <button className="btn" onClick={login}>Masuk dengan Google</button>
        : <p className="rounded border border-seal p-4">Supabase belum dikonfigurasi. Isi .env.local sesuai README.</p>}
      {msg && <p role="alert" className="mt-3">{msg}</p>}
    </main>
  );
}
