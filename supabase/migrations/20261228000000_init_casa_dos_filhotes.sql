-- =============================================================================
-- CASA DOS FILHOTES - SCHEMA SUPABASE (versionado para GitHub / Supabase CLI)
-- Aplicado no projeto Supabase: bjzlmampeqdivlkswctn (us-east-1)
-- =============================================================================

create or replace function public.atualizar_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

revoke all on function public.atualizar_updated_at() from public, anon, authenticated;

create table if not exists public.racas (
  id uuid primary key default gen_random_uuid(),
  nome text not null unique,
  slug text not null unique,
  porte text not null check (porte in ('pequeno', 'medio', 'grande', 'gigante')),
  descricao text,
  temperamento text,
  expectativa_vida text,
  imagem_capa_url text,
  destaque boolean not null default false,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.matrizes_padreadores (
  id uuid primary key default gen_random_uuid(),
  raca_id uuid not null references public.racas(id) on delete restrict,
  nome text not null,
  sexo text not null check (sexo in ('macho', 'femea')),
  data_nascimento date,
  cor text,
  pedigree_registro text,
  exames_saude text,
  foto_url text,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ninhadas (
  id uuid primary key default gen_random_uuid(),
  raca_id uuid not null references public.racas(id) on delete restrict,
  mae_id uuid references public.matrizes_padreadores(id) on delete set null,
  pai_id uuid references public.matrizes_padreadores(id) on delete set null,
  titulo text not null,
  data_nascimento date,
  previsao_entrega date,
  status text not null default 'planejada'
    check (status in ('planejada', 'gestacao', 'nascida', 'disponivel', 'finalizada')),
  observacoes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.filhotes (
  id uuid primary key default gen_random_uuid(),
  raca_id uuid not null references public.racas(id) on delete restrict,
  ninhada_id uuid references public.ninhadas(id) on delete set null,
  nome text not null,
  slug text not null unique,
  sexo text not null check (sexo in ('macho', 'femea')),
  data_nascimento date not null,
  cor text,
  preco numeric(10, 2) check (preco is null or preco >= 0),
  status text not null default 'disponivel'
    check (status in ('disponivel', 'reservado', 'vendido', 'indisponivel')),
  pedigree_incluso boolean not null default true,
  microchipado boolean not null default false,
  vermifugado boolean not null default true,
  vacinado boolean not null default false,
  descricao text,
  destaque boolean not null default false,
  foto_principal_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.filhote_fotos (
  id uuid primary key default gen_random_uuid(),
  filhote_id uuid not null references public.filhotes(id) on delete cascade,
  url text not null,
  legenda text,
  ordem integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.filhote_vacinas (
  id uuid primary key default gen_random_uuid(),
  filhote_id uuid not null references public.filhotes(id) on delete cascade,
  tipo text not null check (tipo in ('vacina', 'vermifugo', 'antipulgas', 'consulta')),
  nome text not null,
  data_aplicacao date not null,
  proxima_dose date,
  veterinario text,
  observacoes text,
  created_at timestamptz not null default now()
);

create table if not exists public.reservas_contatos (
  id uuid primary key default gen_random_uuid(),
  filhote_id uuid references public.filhotes(id) on delete set null,
  raca_interesse_id uuid references public.racas(id) on delete set null,
  nome_cliente text not null check (char_length(trim(nome_cliente)) >= 2),
  email text not null check (char_length(trim(email)) >= 5),
  telefone_whatsapp text not null check (char_length(trim(telefone_whatsapp)) >= 8),
  cidade_uf text,
  mensagem text,
  tipo text not null default 'contato'
    check (tipo in ('contato', 'reserva', 'lista_espera', 'visita')),
  status text not null default 'novo'
    check (status in ('novo', 'em_atendimento', 'reservado', 'concluido', 'cancelado')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.depoimentos (
  id uuid primary key default gen_random_uuid(),
  nome_cliente text not null,
  cidade_uf text,
  nome_filhote text,
  raca_nome text,
  avaliacao smallint not null check (avaliacao between 1 and 5),
  comentario text not null,
  foto_url text,
  aprovado boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.dicas (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  resumo text not null,
  conteudo text not null,
  categoria text not null default 'cuidados',
  ordem integer not null default 0,
  ativo boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.faq (
  id uuid primary key default gen_random_uuid(),
  pergunta text not null,
  resposta text not null,
  ordem integer not null default 0,
  ativo boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.configuracoes_site (
  chave text primary key,
  valor text not null,
  descricao text,
  updated_at timestamptz not null default now()
);

-- Triggers updated_at
create or replace trigger trg_racas_updated_at before update on public.racas for each row execute function public.atualizar_updated_at();
create or replace trigger trg_matrizes_updated_at before update on public.matrizes_padreadores for each row execute function public.atualizar_updated_at();
create or replace trigger trg_ninhadas_updated_at before update on public.ninhadas for each row execute function public.atualizar_updated_at();
create or replace trigger trg_filhotes_updated_at before update on public.filhotes for each row execute function public.atualizar_updated_at();
create or replace trigger trg_reservas_updated_at before update on public.reservas_contatos for each row execute function public.atualizar_updated_at();
create or replace trigger trg_config_updated_at before update on public.configuracoes_site for each row execute function public.atualizar_updated_at();

-- Grants explícitos (Data API do Supabase)
grant select on table
  public.racas, public.matrizes_padreadores, public.ninhadas, public.filhotes,
  public.filhote_fotos, public.filhote_vacinas, public.depoimentos, public.dicas,
  public.faq, public.configuracoes_site
to anon, authenticated;

grant insert, update, delete on table
  public.racas, public.matrizes_padreadores, public.ninhadas, public.filhotes,
  public.filhote_fotos, public.filhote_vacinas, public.depoimentos, public.dicas,
  public.faq, public.configuracoes_site
to authenticated;

grant insert on table public.reservas_contatos to anon, authenticated;
grant select, update, delete on table public.reservas_contatos to authenticated;

grant all on table
  public.racas, public.matrizes_padreadores, public.ninhadas, public.filhotes,
  public.filhote_fotos, public.filhote_vacinas, public.reservas_contatos,
  public.depoimentos, public.dicas, public.faq, public.configuracoes_site
to service_role;

-- RLS
alter table public.racas enable row level security;
alter table public.matrizes_padreadores enable row level security;
alter table public.ninhadas enable row level security;
alter table public.filhotes enable row level security;
alter table public.filhote_fotos enable row level security;
alter table public.filhote_vacinas enable row level security;
alter table public.reservas_contatos enable row level security;
alter table public.depoimentos enable row level security;
alter table public.dicas enable row level security;
alter table public.faq enable row level security;
alter table public.configuracoes_site enable row level security;

-- Políticas (resumo: público lê catálogo/conteúdo, envia reservas; admin gerencia tudo via app_metadata.role)
create policy "racas_select_publico_ou_admin" on public.racas for select to anon, authenticated using (ativo = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "racas_insert_admin" on public.racas for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "racas_update_admin" on public.racas for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "racas_delete_admin" on public.racas for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "matrizes_select_publico_ou_admin" on public.matrizes_padreadores for select to anon, authenticated using (ativo = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "matrizes_insert_admin" on public.matrizes_padreadores for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "matrizes_update_admin" on public.matrizes_padreadores for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "matrizes_delete_admin" on public.matrizes_padreadores for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "ninhadas_select_publico" on public.ninhadas for select to anon, authenticated using (true);
create policy "ninhadas_insert_admin" on public.ninhadas for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "ninhadas_update_admin" on public.ninhadas for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "ninhadas_delete_admin" on public.ninhadas for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "filhotes_select_publico_ou_admin" on public.filhotes for select to anon, authenticated using (status <> 'indisponivel' or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhotes_insert_admin" on public.filhotes for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhotes_update_admin" on public.filhotes for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhotes_delete_admin" on public.filhotes for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "filhote_fotos_select_publico" on public.filhote_fotos for select to anon, authenticated using (true);
create policy "filhote_fotos_insert_admin" on public.filhote_fotos for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhote_fotos_update_admin" on public.filhote_fotos for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhote_fotos_delete_admin" on public.filhote_fotos for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "filhote_vacinas_select_publico" on public.filhote_vacinas for select to anon, authenticated using (true);
create policy "filhote_vacinas_insert_admin" on public.filhote_vacinas for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhote_vacinas_update_admin" on public.filhote_vacinas for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "filhote_vacinas_delete_admin" on public.filhote_vacinas for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "reservas_insert_publico" on public.reservas_contatos for insert to anon, authenticated with check (status = 'novo');
create policy "reservas_select_admin" on public.reservas_contatos for select to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "reservas_update_admin" on public.reservas_contatos for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "reservas_delete_admin" on public.reservas_contatos for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "depoimentos_select_publico_ou_admin" on public.depoimentos for select to anon, authenticated using (aprovado = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "depoimentos_insert_admin" on public.depoimentos for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "depoimentos_update_admin" on public.depoimentos for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "depoimentos_delete_admin" on public.depoimentos for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "dicas_select_publico_ou_admin" on public.dicas for select to anon, authenticated using (ativo = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "dicas_insert_admin" on public.dicas for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "dicas_update_admin" on public.dicas for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "dicas_delete_admin" on public.dicas for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "faq_select_publico_ou_admin" on public.faq for select to anon, authenticated using (ativo = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "faq_insert_admin" on public.faq for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "faq_update_admin" on public.faq for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "faq_delete_admin" on public.faq for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

create policy "config_select_publico" on public.configuracoes_site for select to anon, authenticated using (true);
create policy "config_insert_admin" on public.configuracoes_site for insert to authenticated with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "config_update_admin" on public.configuracoes_site for update to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin') with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "config_delete_admin" on public.configuracoes_site for delete to authenticated using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
