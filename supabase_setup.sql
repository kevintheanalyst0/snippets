-- Copia y pega TODO este archivo en el "SQL Editor" de tu proyecto de Supabase
-- (menú lateral izquierdo -> SQL Editor -> New query), y dale "Run".

create table if not exists public.snippets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  category text default '',
  content text not null,
  position double precision not null default 0,
  created_at timestamptz not null default now()
);

-- Activa seguridad a nivel de fila: sin esto, CUALQUIERA con tu URL y llave
-- pública podría leer o modificar la tabla completa.
alter table public.snippets enable row level security;

-- Cada usuario solo puede ver, crear, editar y borrar SUS PROPIAS filas.
create policy "Users manage their own snippets"
  on public.snippets
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Un índice para que ordenar por posición sea rápido incluso con muchos textos.
create index if not exists snippets_user_position_idx
  on public.snippets (user_id, position);
