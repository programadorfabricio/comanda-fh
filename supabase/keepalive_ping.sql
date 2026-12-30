-- Keepalive: função mínima para a rota /api/keepalive gerar atividade no banco
-- sem ler nenhuma tabela. Rodar uma vez no SQL Editor do Supabase.
create or replace function public.ping()
returns boolean
language sql
stable
set search_path = ''
as $$ select true $$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
