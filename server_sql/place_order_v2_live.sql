-- place_order_v2 — adapted to the LIVE production schema (2026-12-11).
-- Fixes vs. the stale "fixed" draft:
--   * orders.address_snapshot (jsonb, NOT NULL) is now populated from p_address.
--   * orders.delivery_slot (text, NOT NULL) is now populated with the slot window.
--   * order_items insert uses the live columns (product_name_snapshot,
--     requested_quantity, unit_price_snapshot) instead of the removed "count".
--   * coupon columns on orders are filled (code/percent/amount/minimum).
--   * Keeps the zone fallback + auto slot creation from the earlier fix.
create or replace function public.place_order_v2(
  p_branch_id uuid,
  p_delivery_zone_id uuid,
  p_delivery_slot_id uuid,
  p_address jsonb,
  p_payment_method text,
  p_note text,
  p_items jsonb,
  p_coupon_code text,
  p_client_request_id uuid default gen_random_uuid()
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_customer uuid := auth.uid();
  v_order_id uuid;
  v_zone_id uuid;
  v_zone_fee numeric := 0;
  v_slot_id uuid;
  v_slot_start timestamptz;
  v_slot_end timestamptz;
  v_slot_label text := '';
  v_subtotal numeric := 0;
  v_discount numeric := 0;
  v_delivery_fee numeric := 0;
  v_total numeric := 0;
  v_percent numeric := 0;
  v_coupon_code text := '';
  v_coupon_minimum numeric := 0;
  v_item jsonb;
  v_product products%rowtype;
  v_qty numeric;
  v_line numeric;
  v_note text;
  v_addr text;
begin
  if v_customer is null then
    raise exception 'authentication_required';
  end if;

  select id into v_order_id
  from orders
  where client_request_id = p_client_request_id and customer_id = v_customer
  limit 1;
  if v_order_id is not null then
    return v_order_id;
  end if;

  if p_delivery_zone_id is not null then
    select id, delivery_fee into v_zone_id, v_zone_fee
    from delivery_zones
    where id = p_delivery_zone_id and is_active
    limit 1;
  end if;
  if v_zone_id is null then
    select id, delivery_fee into v_zone_id, v_zone_fee
    from delivery_zones
    where branch_id = p_branch_id and is_active
    order by created_at
    limit 1;
  end if;
  if v_zone_id is null then
    raise exception 'no_delivery_zone';
  end if;

  v_slot_id := p_delivery_slot_id;
  if v_slot_id is null or not exists (
    select 1 from delivery_slots where id = v_slot_id and is_active
  ) then
    select id into v_slot_id
    from delivery_slots
    where zone_id = v_zone_id and is_active
      and now() between starts_at and ends_at
    order by starts_at
    limit 1;
    if v_slot_id is null then
      insert into delivery_slots
        (branch_id, zone_id, starts_at, ends_at, capacity, booked_count, is_active)
      values (
        p_branch_id, v_zone_id,
        date_trunc('hour', now()),
        date_trunc('hour', now()) + interval '2 hours',
        999, 0, true
      )
      returning id into v_slot_id;
    end if;
  end if;
  if v_slot_id is null then
    raise exception 'no_delivery_slot';
  end if;

  select starts_at, ends_at into v_slot_start, v_slot_end
  from delivery_slots where id = v_slot_id;
  v_slot_label := concat_ws(' - ',
    to_char(v_slot_start at time zone 'Africa/Cairo', 'DD/MM HH24:MI'),
    to_char(v_slot_end at time zone 'Africa/Cairo', 'HH24:MI'));

  v_addr := concat_ws(
    ' | ',
    nullif(trim(coalesce(p_address->>'name', '')), ''),
    nullif(trim(coalesce(p_address->>'phone', '')), ''),
    nullif(trim(coalesce(p_address->>'line', '')), ''),
    nullif(trim(coalesce(p_address->>'city', '')), '')
  );
  v_note := concat_ws(' / ',
    nullif(trim(coalesce(p_note, '')), ''),
    'address: ' || v_addr
  );
  v_coupon_code := coalesce(nullif(trim(p_coupon_code), ''), '');

  insert into orders
    (branch_id, customer_id, status, subtotal, discount, delivery_fee, total,
     payment_method, delivery_zone_id, delivery_slot_id, delivery_slot,
     client_request_id, address_snapshot, customer_note, coupon_code)
  values
    (p_branch_id, v_customer, 'received', 0, 0, 0, 0,
     coalesce(nullif(trim(p_payment_method), ''), 'cash_on_delivery'),
     v_zone_id, v_slot_id, v_slot_label,
     p_client_request_id, p_address, v_note, v_coupon_code)
  returning id into v_order_id;

  for v_item in select * from jsonb_array_elements(p_items) loop
    select * into v_product
    from products
    where branch_id = p_branch_id
      and sku = coalesce(v_item->>'product_id', '')
    limit 1;
    if v_product.id is null then
      begin
        select * into v_product
        from products
        where id::text = coalesce(v_item->>'product_id', '')
        limit 1;
      exception when others then
        v_product := null;
      end;
    end if;
    if v_product.id is null then
      raise exception 'unknown_product: %', coalesce(v_item->>'product_id', '');
    end if;
    v_qty := coalesce((v_item->>'quantity')::numeric, 1);
    if v_qty <= 0 then v_qty := 1; end if;
    v_line := round(v_product.sale_price * v_qty);
    v_subtotal := v_subtotal + v_line;
    insert into order_items
      (order_id, product_id, product_name_snapshot, unit,
       requested_quantity, unit_price_snapshot, line_total)
    values
      (v_order_id, v_product.id, v_product.name, v_product.unit,
       v_qty, v_product.sale_price, v_line);
  end loop;

  if v_coupon_code <> '' then
    select discount_percent, minimum_subtotal into v_percent, v_coupon_minimum
    from coupons
    where branch_id = p_branch_id
      and is_active
      and upper(code) = upper(v_coupon_code)
      and (starts_at is null or starts_at <= now())
      and (ends_at is null or ends_at >= now())
    limit 1;
    if v_percent is not null and v_percent > 0 and v_subtotal >= v_coupon_minimum then
      v_discount := round(v_subtotal * v_percent / 100);
      update coupons
      set uses_count = uses_count + 1
      where branch_id = p_branch_id and upper(code) = upper(v_coupon_code);
    end if;
  end if;

  v_delivery_fee := v_zone_fee;
  if v_subtotal >= 350 then
    v_delivery_fee := 0;
  end if;
  v_total := v_subtotal - v_discount + v_delivery_fee;

  update orders
  set subtotal = v_subtotal,
      discount = v_discount,
      delivery_fee = v_delivery_fee,
      total = v_total,
      coupon_discount_percent = coalesce(v_percent, 0),
      coupon_discount_amount = v_discount,
      coupon_minimum_subtotal = coalesce(v_coupon_minimum, 0)
  where id = v_order_id;

  update delivery_slots
  set booked_count = booked_count + 1
  where id = v_slot_id;

  return v_order_id;
end;
$$;
