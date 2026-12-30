import { createClient } from "@supabase/supabase-js";

// Consulta simples diária (Vercel Cron) para o Supabase não pausar o projeto por inatividade.
// Não lê dados: tenta public.ping() (supabase/keepalive_ping.sql) e, sem ela,
// uma consulta que o RLS/grants barra — a resposta do banco já gera a atividade.
export const dynamic = "force-dynamic";

export async function GET() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
  if (!url || !key) {
    return Response.json(
      { ok: false, erro: "variáveis do Supabase ausentes", at: new Date().toISOString() },
      { status: 500 }
    );
  }
  const supabase = createClient(url, key);
  const { error: erroPing } = await supabase.rpc("ping");
  if (!erroPing) {
    return Response.json({ ok: true, erro: null, at: new Date().toISOString() });
  }
  const { error } = await supabase.from("empresas").select("id").limit(1);
  // "permission denied" = banco acordado e respondendo, só sem leitura para anon (esperado).
  const acordado = !error || /permission denied/i.test(error.message);
  return Response.json(
    { ok: acordado, erro: acordado ? null : error?.message, at: new Date().toISOString() },
    { status: acordado ? 200 : 500 }
  );
}
