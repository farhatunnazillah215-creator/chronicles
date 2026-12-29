import { createContext, useCallback, useContext, useEffect, useState, ReactNode } from "react";
import type { Session } from "@supabase/supabase-js";
import { supabase } from "./supabase";
export type Profile = { id: string; role: "student" | "teacher"; display_name: string | null; grade: number | null };
type Auth = { session: Session | null; profile: Profile | null; loading: boolean; error: string; reload: () => Promise<void> };
const Ctx = createContext<Auth>(null!);
export const useAuth = () => useContext(Ctx);
export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [ready, setReady] = useState(!supabase);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [error, setError] = useState("");
  const uid = session?.user.id;
  useEffect(() => {
    const sub = supabase?.auth.onAuthStateChange((_e, s) => { setSession(s); setReady(true); });
    return () => sub?.data.subscription.unsubscribe();
  }, []);
  const reload = useCallback(async () => {
    if (!supabase || !uid) return setProfile(null);
    const { data, error } = await supabase.from("profiles").select("*").eq("id", uid).single();
    setError(error?.message ?? ""); setProfile(data);
  }, [uid]);
  useEffect(() => { reload(); }, [reload]);
  const loading = !ready || (!!uid && profile?.id !== uid && !error);
  return <Ctx.Provider value={{ session, profile, loading, error, reload }}>{children}</Ctx.Provider>;
}
