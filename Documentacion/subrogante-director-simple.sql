-- =====================================================================
-- Control Ferretería — Subrogancia simplificada (solo cambia la firma)
-- =====================================================================
-- Reemplaza el enfoque anterior (rol aparte 'subrogante_director'):
--   * Matías es un usuario "Director de Obras" normal: mismo menú, mismos flujos.
--   * El Director/Administrador activa la subrogancia eligiendo a Matías.
--   * Mientras esté activa, lo que Matías apruebe se firma como
--     "Director de Obras Municipales (S)" (con su firma). Nada más cambia.
-- Requiere haber corrido antes subrogante-director.sql. Es idempotente.
-- =====================================================================

begin;

-- 1) Fuera el rol aparte: quien lo tenga pasa a Director normal ----------------------
update perfiles set rol = 'lector_operativo' where rol = 'subrogante_director';
alter table perfiles drop constraint if exists perfiles_rol_check;
alter table perfiles add constraint perfiles_rol_check
  check (rol in ('admin','admin_ito','solicitante','solicitante_obras',
                 'lector_operativo','lector_pagos','lector_ejecutivo','pendiente'));

-- 2) rol_actual() vuelve a ser el original (sin mapeo de subrogancia) -------------------
create or replace function public.rol_actual()
returns text language sql stable security definer set search_path = public as $$
  select rol from public.perfiles where id = auth.uid()
$$;

-- 3) "Subrogante actual" = la persona designada, con la subrogancia vigente ---------------
create or replace function public.es_subrogante_actual()
returns boolean language sql stable security definer set search_path = public as $$
  select public._subrogancia_vigente(auth.uid())
$$;

-- 4) Se designa a un Director de Obras existente --------------------------------------
create or replace function public.subrogancia_estado()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare s subrogancia%rowtype;
begin
  if public.rol_actual() not in ('admin', 'lector_operativo') or public.es_subrogante_actual() then
    raise exception 'Solo el Director de Obras o el Administrador administran la subrogancia.';
  end if;
  select * into s from subrogancia where id;
  return jsonb_build_object(
    'activa', s.activa,
    'vigente', s.activa and (s.hasta is null or s.hasta >= current_date),
    'subrogante_id', s.subrogante_id,
    'subrogante_nombre', (select nombre from perfiles where id = s.subrogante_id),
    'desde', s.desde, 'hasta', s.hasta,
    'candidatos', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'nombre', nombre) order by nombre)
                            from perfiles where rol = 'lector_operativo' and id <> auth.uid()), '[]'::jsonb),
    'historial', coalesce((select jsonb_agg(jsonb_build_object(
                              'accion', h.accion, 'hecho_en', h.hecho_en, 'hasta', h.hasta,
                              'subrogante', (select nombre from perfiles where id = h.subrogante_id),
                              'por', (select nombre from perfiles where id = h.hecho_por)) order by h.hecho_en desc)
                           from (select * from subrogancia_historial order by hecho_en desc limit 10) h), '[]'::jsonb));
end $$;

create or replace function public.activar_subrogancia(p_subrogante uuid, p_hasta date default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if public.rol_actual() not in ('admin', 'lector_operativo') or public.es_subrogante_actual() then
    raise exception 'Solo el Director de Obras o el Administrador pueden activar la subrogancia.';
  end if;
  if not exists (select 1 from perfiles where id = p_subrogante and rol = 'lector_operativo') then
    raise exception 'La persona subrogante debe ser un usuario con rol Director de Obras.';
  end if;
  if p_hasta is not null and p_hasta < current_date then
    raise exception 'La fecha de término no puede ser anterior a hoy.';
  end if;
  update subrogancia
     set activa = true, subrogante_id = p_subrogante, desde = now(), hasta = p_hasta,
         activado_por = auth.uid(), actualizado_en = now()
   where id;
  insert into subrogancia_historial (accion, subrogante_id, hasta, hecho_por)
  values ('activar', p_subrogante, p_hasta, auth.uid());
end $$;

commit;
