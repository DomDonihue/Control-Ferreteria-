-- =====================================================================
-- Control Ferretería — Cotización Obras: originales de las 3 cotizaciones
-- =====================================================================
-- Para respaldar los montos, cada una de las 3 ofertas (Hevia y las 2
-- externas) debe tener adjunto el PDF ORIGINAL del proveedor antes de enviar
-- la cotización al Director. Aplica solo a las cotizaciones NUEVAS (creadas
-- después de correr este script); las que ya estaban en curso siguen igual.
--
-- Además, una vez aprobada la compra, el original de cada oferta ya no se
-- puede cambiar ni quitar: queda como respaldo del expediente.
-- Es idempotente. Correr UNA vez en el SQL Editor de Supabase.
-- =====================================================================

begin;

-- Las existentes quedan sin exigencia (false); las nuevas nacen con exigencia (true).
alter table proceso_cotizacion add column if not exists exige_originales boolean not null default false;
alter table proceso_cotizacion alter column exige_originales set default true;

-- 1) No se envía al Director sin los 3 originales -----------------------------------
create or replace function public.fn_exigir_originales()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.estado = 'evaluacion' and old.estado is distinct from 'evaluacion' and new.exige_originales then
    if (select count(*) from proceso_cotizacion_oferta
        where proceso_id = new.id and nullif(btrim(coalesce(archivo_url, '')), '') is not null) < 3 then
      raise exception 'Cada una de las 3 cotizaciones necesita adjunto su PDF original del proveedor.';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists trg_exigir_originales on proceso_cotizacion;
create trigger trg_exigir_originales
  before update on proceso_cotizacion
  for each row execute function public.fn_exigir_originales();

-- 2) Aprobada la compra, el original queda fijo -----------------------------------------
create or replace function public.fn_fijar_original()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_estado text; v_exige boolean; v_id uuid;
begin
  v_id := case when tg_op = 'DELETE' then old.proceso_id else new.proceso_id end;
  select estado, exige_originales into v_estado, v_exige from proceso_cotizacion where id = v_id;
  if v_exige and v_estado = 'solicitud_creada'
     and (tg_op = 'DELETE' or new.archivo_url is distinct from old.archivo_url) then
    raise exception 'La compra ya fue aprobada: el original de la cotización queda como respaldo y no se puede cambiar.';
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end $$;

drop trigger if exists trg_fijar_original on proceso_cotizacion_oferta;
create trigger trg_fijar_original
  before update or delete on proceso_cotizacion_oferta
  for each row execute function public.fn_fijar_original();

commit;
