-- Backfill missing buyer/seller rows in conversation_participants and add a
-- trigger so any future conversations seed these rows automatically.
--
-- Run in the Supabase SQL editor. Idempotent — safe to re-run.

-- 1. Backfill existing conversations
insert into public.conversation_participants (conversation_id, user_id, role)
select c.id, c.buyer_id, 'buyer'
from public.conversations c
where c.buyer_id is not null
on conflict (conversation_id, user_id) do nothing;

insert into public.conversation_participants (conversation_id, user_id, role)
select c.id, c.seller_id, 'seller'
from public.conversations c
where c.seller_id is not null
on conflict (conversation_id, user_id) do nothing;

-- 2. Trigger to auto-seed buyer + seller on every new conversation
create or replace function public.seed_conversation_participants()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.buyer_id is not null then
    insert into public.conversation_participants (conversation_id, user_id, role)
    values (new.id, new.buyer_id, 'buyer')
    on conflict (conversation_id, user_id) do nothing;
  end if;

  if new.seller_id is not null then
    insert into public.conversation_participants (conversation_id, user_id, role)
    values (new.id, new.seller_id, 'seller')
    on conflict (conversation_id, user_id) do nothing;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_seed_conversation_participants on public.conversations;
create trigger trg_seed_conversation_participants
after insert on public.conversations
for each row
execute function public.seed_conversation_participants();
