-- TRIVA commerce foundation
-- Standard product sales only. No recruitment, referral-reward, pyramid,
-- or network-marketing tables or business rules are defined here.
-- Run this migration in the Supabase SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  role text not null default 'customer' check (role in ('customer', 'admin')),
  terms_version text,
  terms_accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles
  add column if not exists terms_version text,
  add column if not exists terms_accepted_at timestamptz;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone, terms_version, terms_accepted_at)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(new.raw_user_meta_data ->> 'phone', ''),
    nullif(new.raw_user_meta_data ->> 'terms_version', ''),
    nullif(new.raw_user_meta_data ->> 'terms_accepted_at', '')::timestamptz
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_triva on auth.users;
create trigger on_auth_user_created_triva
after insert on auth.users
for each row execute function public.handle_new_user();

create or replace function public.is_triva_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

revoke all on function public.is_triva_admin() from public;
grant execute on function public.is_triva_admin() to authenticated;

create table if not exists public.purchase_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  requested_model text not null check (requested_model in ('iPhone 18', 'iPhone 18 Pro', 'iPhone 18 Pro Max')),
  storage_gb integer not null check (storage_gb in (256, 512, 1024, 2048)),
  color text not null check (color in ('Light Blue', 'Black', 'Silver', 'Burgundy')),
  contact_phone text not null,
  customer_note text,
  status text not null default 'submitted'
    check (status in ('submitted', 'quoted', 'accepted', 'declined', 'cancelled', 'converted')),
  quoted_price_omr numeric(12,3),
  down_payment_omr numeric(12,3),
  installment_count integer,
  installment_frequency text check (installment_frequency in ('monthly', 'quarterly', 'annually')),
  admin_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint quote_amounts_nonnegative check (
    (quoted_price_omr is null or quoted_price_omr > 0)
    and (down_payment_omr is null or down_payment_omr >= 0)
    and (quoted_price_omr is null or down_payment_omr is null or down_payment_omr <= quoted_price_omr)
  ),
  constraint quote_installments_valid check (
    installment_count is null or installment_count between 0 and 60
  ),
  constraint quote_schedule_consistent check (
    (quoted_price_omr is null and down_payment_omr is null
      and installment_count is null and installment_frequency is null)
    or
    (quoted_price_omr is not null and down_payment_omr is not null
      and (
        (round(quoted_price_omr - down_payment_omr, 3) = 0
          and coalesce(installment_count, 0) = 0)
        or
        (round(quoted_price_omr - down_payment_omr, 3) > 0
          and installment_count between 1 and 60
          and installment_frequency is not null)
      ))
  )
);

drop trigger if exists purchase_requests_set_updated_at on public.purchase_requests;
create trigger purchase_requests_set_updated_at
before update on public.purchase_requests
for each row execute function public.set_updated_at();

create table if not exists public.sales_orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid not null references auth.users(id) on delete restrict,
  purchase_request_id uuid unique references public.purchase_requests(id) on delete restrict,
  model text not null,
  storage_gb integer not null check (storage_gb in (256, 512, 1024, 2048)),
  color text not null,
  currency text not null default 'OMR' check (currency = 'OMR'),
  total_price_omr numeric(12,3) not null check (total_price_omr > 0),
  down_payment_omr numeric(12,3) not null check (down_payment_omr >= 0),
  balance_omr numeric(12,3) not null check (balance_omr >= 0),
  installment_count integer not null default 0 check (installment_count between 0 and 60),
  installment_frequency text check (installment_frequency in ('monthly', 'quarterly', 'annually')),
  status text not null default 'awaiting_contract'
    check (status in ('awaiting_contract', 'awaiting_payment', 'processing', 'shipped', 'completed', 'cancelled')),
  terms_version text,
  contract_accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint order_balance_matches check (
    round(total_price_omr - down_payment_omr, 3) = balance_omr
  ),
  constraint order_schedule_consistent check (
    (installment_count = 0 and balance_omr = 0)
    or (installment_count > 0 and installment_frequency is not null)
  )
);

drop trigger if exists sales_orders_set_updated_at on public.sales_orders;
create trigger sales_orders_set_updated_at
before update on public.sales_orders
for each row execute function public.set_updated_at();

create table if not exists public.payment_records (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.sales_orders(id) on delete restrict,
  amount_omr numeric(12,3) not null check (amount_omr > 0),
  payment_type text not null check (payment_type in ('deposit', 'installment', 'full_payment', 'refund')),
  method text not null check (method in ('bank_transfer', 'cash', 'ompay', 'other')),
  provider_reference text,
  status text not null default 'pending'
    check (status in ('pending', 'verified', 'failed', 'refunded')),
  received_at timestamptz,
  verified_at timestamptz,
  verified_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.installment_schedule (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.sales_orders(id) on delete restrict,
  sequence_number integer not null check (sequence_number > 0),
  amount_omr numeric(12,3) not null check (amount_omr > 0),
  due_date date not null,
  paid_amount_omr numeric(12,3) not null default 0 check (paid_amount_omr >= 0),
  status text not null default 'scheduled'
    check (status in ('scheduled', 'partially_paid', 'paid', 'overdue', 'waived')),
  created_at timestamptz not null default now(),
  unique(order_id, sequence_number),
  check (paid_amount_omr <= amount_omr)
);

alter table public.profiles enable row level security;
alter table public.purchase_requests enable row level security;
alter table public.sales_orders enable row level security;
alter table public.payment_records enable row level security;
alter table public.installment_schedule enable row level security;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin"
on public.profiles for select to authenticated
using (id = auth.uid() or public.is_triva_admin());

drop policy if exists "customer update own profile" on public.profiles;
create policy "customer update own profile"
on public.profiles for update to authenticated
using (id = auth.uid())
with check (id = auth.uid() and role = 'customer');

drop policy if exists "admin manage profiles" on public.profiles;
create policy "admin manage profiles"
on public.profiles for all to authenticated
using (public.is_triva_admin())
with check (public.is_triva_admin());

drop policy if exists "customer read own purchase requests" on public.purchase_requests;
create policy "customer read own purchase requests"
on public.purchase_requests for select to authenticated
using (user_id = auth.uid() or public.is_triva_admin());

drop policy if exists "customer create purchase request" on public.purchase_requests;
create policy "customer create purchase request"
on public.purchase_requests for insert to authenticated
with check (
  user_id = auth.uid()
  and status = 'submitted'
  and quoted_price_omr is null
  and down_payment_omr is null
  and installment_count is null
  and admin_note is null
);

drop policy if exists "admin manage purchase requests" on public.purchase_requests;
create policy "admin manage purchase requests"
on public.purchase_requests for all to authenticated
using (public.is_triva_admin())
with check (public.is_triva_admin());

drop policy if exists "customer read own orders" on public.sales_orders;
create policy "customer read own orders"
on public.sales_orders for select to authenticated
using (user_id = auth.uid() or public.is_triva_admin());

drop policy if exists "admin manage orders" on public.sales_orders;
create policy "admin manage orders"
on public.sales_orders for all to authenticated
using (public.is_triva_admin())
with check (public.is_triva_admin());

drop policy if exists "customer read own payments" on public.payment_records;
create policy "customer read own payments"
on public.payment_records for select to authenticated
using (
  exists (
    select 1 from public.sales_orders o
    where o.id = payment_records.order_id and o.user_id = auth.uid()
  )
  or public.is_triva_admin()
);

drop policy if exists "admin manage payments" on public.payment_records;
create policy "admin manage payments"
on public.payment_records for all to authenticated
using (public.is_triva_admin())
with check (public.is_triva_admin());

drop policy if exists "customer read own installments" on public.installment_schedule;
create policy "customer read own installments"
on public.installment_schedule for select to authenticated
using (
  exists (
    select 1 from public.sales_orders o
    where o.id = installment_schedule.order_id and o.user_id = auth.uid()
  )
  or public.is_triva_admin()
);

drop policy if exists "admin manage installments" on public.installment_schedule;
create policy "admin manage installments"
on public.installment_schedule for all to authenticated
using (public.is_triva_admin())
with check (public.is_triva_admin());

grant select, update on public.profiles to authenticated;
grant select, insert on public.purchase_requests to authenticated;
grant select on public.sales_orders to authenticated;
grant select on public.payment_records to authenticated;
grant select on public.installment_schedule to authenticated;

-- Customers cannot write order, payment, instalment, or role records directly.
-- Never expose a Supabase service-role key in the browser.


-- Quote workflow. A customer can request formal contract preparation for a quote;
-- this is not an acceptance of credit terms or authorization to collect money.
create or replace function public.accept_purchase_quote(p_request_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.purchase_requests
  set status = 'accepted'
  where id = p_request_id
    and user_id = auth.uid()
    and status = 'quoted'
    and quoted_price_omr is not null
    and down_payment_omr is not null;

  if not found then
    raise exception 'Quote is unavailable or no longer eligible for this action.';
  end if;
end;
$$;

revoke all on function public.accept_purchase_quote(uuid) from public;
grant execute on function public.accept_purchase_quote(uuid) to authenticated;

-- An administrator converts a customer-approved quote into a draft sales order.
-- Contract signature, payment collection and delivery remain separate steps.
create or replace function public.create_sales_order_from_accepted_request(p_request_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  request_row public.purchase_requests%rowtype;
  new_order_id uuid;
  new_order_number text;
  remaining_balance numeric(12,3);
  schedule_count integer;
  schedule_frequency text;
begin
  if not public.is_triva_admin() then
    raise exception 'Administrator permission required.';
  end if;

  select * into request_row
  from public.purchase_requests
  where id = p_request_id and status = 'accepted'
  for update;

  if not found then
    raise exception 'The customer has not requested formal contract preparation for this quote.';
  end if;

  if request_row.quoted_price_omr is null or request_row.down_payment_omr is null then
    raise exception 'The quote is incomplete.';
  end if;

  if exists (
    select 1 from public.sales_orders
    where purchase_request_id = request_row.id
  ) then
    raise exception 'A sales order already exists for this request.';
  end if;

  remaining_balance := round(request_row.quoted_price_omr - request_row.down_payment_omr, 3);
  schedule_count := coalesce(request_row.installment_count, 0);
  schedule_frequency := request_row.installment_frequency;

  if remaining_balance = 0 then
    schedule_count := 0;
    schedule_frequency := null;
  elsif schedule_count <= 0 or schedule_frequency is null then
    raise exception 'A valid reviewed repayment schedule is required for a remaining balance.';
  end if;

  new_order_number := 'TRV-' || to_char(now(), 'YYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  insert into public.sales_orders (
    order_number, user_id, purchase_request_id, model, storage_gb, color,
    currency, total_price_omr, down_payment_omr, balance_omr,
    installment_count, installment_frequency, status, terms_version
  ) values (
    new_order_number, request_row.user_id, request_row.id,
    request_row.requested_model, request_row.storage_gb, request_row.color,
    'OMR', request_row.quoted_price_omr, request_row.down_payment_omr,
    remaining_balance, schedule_count, schedule_frequency,
    'awaiting_contract', null
  )
  returning id into new_order_id;

  update public.purchase_requests
  set status = 'converted'
  where id = request_row.id;

  return new_order_id;
end;
$$;

revoke all on function public.create_sales_order_from_accepted_request(uuid) from public;
grant execute on function public.create_sales_order_from_accepted_request(uuid) to authenticated;

-- RLS policies still restrict writes; these grants only make the admin policies usable.
grant select, insert, update, delete on public.purchase_requests to authenticated;
grant select, insert, update, delete on public.sales_orders to authenticated;
grant select, insert, update, delete on public.payment_records to authenticated;
grant select, insert, update, delete on public.installment_schedule to authenticated;


-- Prevent pending or verified collection records from exceeding the order total.
-- The function is SECURITY DEFINER so the aggregate check sees all records for the order.
create or replace function public.guard_payment_record_total()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  order_total numeric(12,3);
  already_recorded numeric(12,3);
begin
  if new.payment_type = 'refund' or new.status in ('failed', 'refunded') then
    return new;
  end if;

  select total_price_omr into order_total
  from public.sales_orders
  where id = new.order_id;

  if order_total is null then
    raise exception 'Sales order does not exist.';
  end if;

  select coalesce(sum(amount_omr), 0) into already_recorded
  from public.payment_records
  where order_id = new.order_id
    and payment_type <> 'refund'
    and status not in ('failed', 'refunded')
    and (tg_op = 'INSERT' or id <> new.id);

  if already_recorded + new.amount_omr > order_total then
    raise exception 'Payment records cannot exceed the sales order total.';
  end if;

  return new;
end;
$$;

drop trigger if exists payment_records_guard_total on public.payment_records;
create trigger payment_records_guard_total
before insert or update on public.payment_records
for each row execute function public.guard_payment_record_total();

-- Create instalment entries through a single admin-only transaction and enforce
-- that their combined scheduled total never exceeds the agreed order balance.
create or replace function public.create_installment_for_order(
  p_order_id uuid,
  p_sequence_number integer,
  p_amount_omr numeric,
  p_due_date date
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  order_row public.sales_orders%rowtype;
  already_scheduled numeric(12,3);
  new_installment_id uuid;
begin
  if not public.is_triva_admin() then
    raise exception 'Administrator permission required.';
  end if;

  if p_sequence_number is null or p_sequence_number < 1
    or p_amount_omr is null or p_amount_omr <= 0
    or p_due_date is null then
    raise exception 'Invalid instalment details.';
  end if;

  select * into order_row
  from public.sales_orders
  where id = p_order_id
  for update;

  if not found then
    raise exception 'Sales order does not exist.';
  end if;

  select coalesce(sum(amount_omr), 0) into already_scheduled
  from public.installment_schedule
  where order_id = p_order_id;

  if already_scheduled + p_amount_omr > order_row.balance_omr then
    raise exception 'The instalment schedule cannot exceed the agreed balance.';
  end if;

  insert into public.installment_schedule (
    order_id, sequence_number, amount_omr, due_date, status
  ) values (
    p_order_id, p_sequence_number, p_amount_omr, p_due_date, 'scheduled'
  )
  returning id into new_installment_id;

  return new_installment_id;
end;
$$;

revoke all on function public.create_installment_for_order(uuid, integer, numeric, date) from public;
grant execute on function public.create_installment_for_order(uuid, integer, numeric, date) to authenticated;
