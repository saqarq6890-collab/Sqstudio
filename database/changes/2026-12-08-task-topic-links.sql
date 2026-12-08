-- SQ Planner: task ↔ learning topic links
-- Applied to Supabase project xysdikcdudecfporrxqc on 2026-12-08.
-- This file records the database change; it is not auto-executed by Cloudflare.

create table if not exists public.task_topic_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid not null unique references public.tasks(id) on delete cascade,
  topic_id uuid not null references public.learning_topics(id) on delete cascade,
  link_type text not null default 'learning'
    check (link_type in ('learning','review')),
  created_at timestamptz not null default now()
);

create index if not exists task_topic_links_topic_type_idx
  on public.task_topic_links(topic_id, link_type);

create index if not exists task_topic_links_user_id_idx
  on public.task_topic_links(user_id);

alter table public.task_topic_links enable row level security;

drop policy if exists task_topic_links_own_all on public.task_topic_links;
create policy task_topic_links_own_all
  on public.task_topic_links
  for all
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on table public.task_topic_links from anon, authenticated;
grant select, insert, update, delete on table public.task_topic_links to authenticated;

create or replace function public.enforce_task_topic_link_ownership()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  task_owner uuid;
  topic_owner uuid;
begin
  select t.user_id into task_owner
  from public.tasks as t
  where t.id = new.task_id;

  select lt.user_id into topic_owner
  from public.learning_topics as lt
  where lt.id = new.topic_id;

  if task_owner is null
     or topic_owner is null
     or new.user_id is distinct from task_owner
     or new.user_id is distinct from topic_owner then
    raise exception 'Task and learning topic must belong to the same user as the link';
  end if;

  return new;
end;
$$;

drop trigger if exists task_topic_links_validate_owner on public.task_topic_links;
create trigger task_topic_links_validate_owner
before insert or update of user_id, task_id, topic_id
on public.task_topic_links
for each row
execute function public.enforce_task_topic_link_ownership();

create or replace function public.recalculate_task_linked_topic(
  p_topic_id uuid,
  p_user_id uuid
)
returns void
language plpgsql
set search_path = ''
as $$
declare
  total_count integer;
  done_count integer;
  progress_count integer;
  next_status text;
begin
  if p_topic_id is null or p_user_id is null then
    return;
  end if;

  select
    count(*)::integer,
    count(*) filter (where t.status = 'done')::integer,
    count(*) filter (where t.status = 'in_progress')::integer
  into total_count, done_count, progress_count
  from public.task_topic_links as l
  join public.tasks as t on t.id = l.task_id
  where l.topic_id = p_topic_id
    and l.user_id = p_user_id
    and l.link_type = 'learning'
    and t.user_id = p_user_id;

  -- Keep the last known topic status when no initial-learning tasks remain.
  if total_count = 0 then
    return;
  end if;

  if done_count = total_count then
    next_status := 'done';
  elsif done_count > 0 or progress_count > 0 then
    next_status := 'in_progress';
  else
    next_status := 'todo';
  end if;

  update public.learning_topics
  set status = next_status,
      completed_at = case
        when next_status = 'done' then coalesce(completed_at, now())
        else null
      end,
      updated_at = now()
  where id = p_topic_id
    and user_id = p_user_id;
end;
$$;

create or replace function public.sync_topic_status_after_task_change()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  linked_topic_id uuid;
begin
  select l.topic_id into linked_topic_id
  from public.task_topic_links as l
  where l.task_id = new.id
    and l.user_id = new.user_id
    and l.link_type = 'learning';

  if linked_topic_id is not null then
    perform public.recalculate_task_linked_topic(linked_topic_id, new.user_id);
  end if;

  return new;
end;
$$;

create or replace function public.sync_topic_status_after_link_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    if old.link_type = 'learning' then
      perform public.recalculate_task_linked_topic(old.topic_id, old.user_id);
    end if;
    return old;
  end if;

  if tg_op = 'UPDATE' then
    if old.link_type = 'learning' then
      perform public.recalculate_task_linked_topic(old.topic_id, old.user_id);
    end if;
  end if;

  if new.link_type = 'learning' then
    perform public.recalculate_task_linked_topic(new.topic_id, new.user_id);
  end if;

  return new;
end;
$$;

drop trigger if exists tasks_sync_learning_topic_status on public.tasks;
create trigger tasks_sync_learning_topic_status
after update of status on public.tasks
for each row
when (old.status is distinct from new.status)
execute function public.sync_topic_status_after_task_change();

drop trigger if exists task_topic_links_sync_learning_topic_status on public.task_topic_links;
create trigger task_topic_links_sync_learning_topic_status
after insert or update or delete on public.task_topic_links
for each row
execute function public.sync_topic_status_after_link_change();

revoke all on function public.recalculate_task_linked_topic(uuid, uuid) from public, anon, authenticated;
grant execute on function public.recalculate_task_linked_topic(uuid, uuid) to authenticated;
revoke all on function public.sync_topic_status_after_task_change() from public, anon, authenticated;
revoke all on function public.sync_topic_status_after_link_change() from public, anon, authenticated;
