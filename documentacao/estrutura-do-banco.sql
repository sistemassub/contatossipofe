-- =====================================================================
-- CONECTA SIPOFE · estrutura do banco de dados (Supabase / PostgreSQL)
-- Gerado a partir do banco em uso (projeto Supabase "Agenda SCPMA").
-- Serve para recriar o banco em outro projeto Supabase/PostgreSQL.
--
-- DEPENDÊNCIA: o Conecta usa as mesmas contas do Hub SCPMA.
--   * Login: e-mail no formato  <usuario>@scpma.local  (Supabase Auth)
--   * Autorização: tabela public.usuarios_autorizados, do Hub, com as colunas
--     nome_usuario, nome_completo, unidade, nivel_acesso ('admin'|'usuario'),
--     senha_criada, ...
--   Ao migrar sem o Hub, crie essa tabela (ou adapte as funções abaixo).
-- =====================================================================

-- Usuário logado (parte antes do @ do e-mail @scpma.local)
create or replace function public.agenda_my_username()
 returns text language sql stable set search_path to 'public' as $$
  select case when lower(coalesce(auth.jwt() ->> 'email', '')) like '%@scpma.local'
    then lower(split_part(auth.jwt() ->> 'email', '@', 1)) else '' end;
$$;

-- ---------- tabelas ----------
-- Todos os dados ficam em sipofe_docs: um registro por item, com o conteúdo em JSON
-- (ver dicionario-de-dados.md para os campos de cada coleção).
create table public.sipofe_docs (
  colecao text not null,
  id bigint not null,
  ordem integer not null default 0,
  dados jsonb not null,
  criado_em timestamp with time zone not null default now(),
  atualizado_em timestamp with time zone not null default now(),
  atualizado_por text,
  constraint sipofe_docs_pkey primary key (colecao, id),
  constraint sipofe_docs_colecao_check check (colecao = any (array['orgao','eixo','fc','entrevista','etapa','registro','visita','config','funcao']))
);

-- Registro das últimas alterações mostradas na tela inicial
create table public.sipofe_log (
  id bigserial primary key,
  quando timestamp with time zone not null default now(),
  quem text not null,
  o_que text not null check (length(o_que) <= 500)
);

-- Administradores só do Conecta (além dos administradores do Hub)
create table public.sipofe_admins (
  nome_usuario text primary key,
  criado_em timestamp with time zone not null default now()
);

-- ---------- quem pode o quê ----------
create or replace function public.sipofe_usuario()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce(auth.jwt() ->> 'email','') like '%@scpma.local'
     and exists (select 1 from usuarios_autorizados ua where lower(ua.nome_usuario) = public.agenda_my_username());
$$;

create or replace function public.sipofe_admin()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce(auth.jwt() ->> 'email','') like '%@scpma.local'
     and exists (select 1 from usuarios_autorizados ua where lower(ua.nome_usuario) = public.agenda_my_username())
     and (
       exists (select 1 from usuarios_autorizados ua where lower(ua.nome_usuario) = public.agenda_my_username() and ua.nivel_acesso = 'admin')
       or exists (select 1 from sipofe_admins sa where lower(sa.nome_usuario) = public.agenda_my_username())
     );
$$;

-- Data e autor de cada alteração (usado também para avisar edições simultâneas)
create or replace function public.sipofe_docs_audit()
 returns trigger language plpgsql set search_path to 'public' as $$
begin
  new.atualizado_em := now();
  new.atualizado_por := nullif(public.agenda_my_username(), '');
  if tg_op = 'INSERT' then new.criado_em := coalesce(new.criado_em, now()); end if;
  return new;
end $$;
create trigger sipofe_docs_audit before insert or update on public.sipofe_docs
  for each row execute function public.sipofe_docs_audit();

-- ---------- segurança por linha (RLS) ----------
alter table public.sipofe_docs enable row level security;
alter table public.sipofe_log enable row level security;
alter table public.sipofe_admins enable row level security;   -- sem políticas: ninguém lê pela API

create policy "sipofe_docs_ler"     on public.sipofe_docs for select to authenticated using (sipofe_usuario());
create policy "sipofe_docs_inserir" on public.sipofe_docs for insert to authenticated with check (sipofe_admin());
create policy "sipofe_docs_editar"  on public.sipofe_docs for update to authenticated using (sipofe_admin()) with check (sipofe_admin());
create policy "sipofe_docs_excluir" on public.sipofe_docs for delete to authenticated using (sipofe_admin());
create policy "sipofe_log_ler"      on public.sipofe_log for select to authenticated using (sipofe_usuario());
create policy "sipofe_log_inserir"  on public.sipofe_log for insert to authenticated with check (sipofe_admin() and quem = agenda_my_username());

-- Atualização em tempo real entre usuários (Supabase Realtime)
alter publication supabase_realtime add table public.sipofe_docs;

-- Observação: existiu uma função pública "sipofe_publico" para o antigo modo visitante.
-- Ela foi desativada (sem permissão de uso) e não é necessária numa migração.

-- Dados setoriais (coleção 'funcao'): qualquer usuário autorizado pode incluir e editar
-- (excluir continua só com administradores)
create policy "sipofe_funcao_inserir" on public.sipofe_docs for insert to authenticated
  with check (colecao = 'funcao' and sipofe_usuario());
create policy "sipofe_funcao_editar" on public.sipofe_docs for update to authenticated
  using (colecao = 'funcao' and sipofe_usuario()) with check (colecao = 'funcao' and sipofe_usuario());
create policy "sipofe_log_inserir_usuario" on public.sipofe_log for insert to authenticated
  with check (sipofe_usuario() and quem = agenda_my_username() and o_que like 'Dados setoriais%');
