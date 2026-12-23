-- =====================================================================
-- Control Ferretería — Arreglo de anular_factura(): ids de movimiento_saldo
-- =====================================================================
--
-- Síntoma al anular una factura:
--   No se pudo anular: invalid input syntax for type bigint: "<uuid>"
--
-- Causa: en la base real movimiento_saldo.id es uuid, pero anular_factura()
-- guardaba ese id en variables bigint y movimiento_saldo.reversa_de era bigint.
--
-- Este script:
--   1) pasa reversa_de a uuid (solo si está vacía; si tuviera datos se detiene
--      sin cambiar nada)
--   2) redefine anular_factura() con variables uuid (misma lógica de siempre)
--
-- No toca facturas, compras ni movimientos existentes. Es idempotente.
-- Correr UNA vez en el SQL Editor de Supabase.
-- =====================================================================

begin;

do $$
declare v_tipo text; v_con_datos bigint;
begin
  select data_type into v_tipo
    from information_schema.columns
   where table_schema = 'public' and table_name = 'movimiento_saldo' and column_name = 'reversa_de';

  if v_tipo = 'bigint' then
    select count(*) into v_con_datos from movimiento_saldo where reversa_de is not null;
    if v_con_datos > 0 then
      raise exception 'movimiento_saldo.reversa_de tiene % filas con datos: no se cambia el tipo. Avisa antes de seguir.', v_con_datos;
    end if;
    alter table movimiento_saldo alter column reversa_de type uuid using null;
  end if;
end $$;

create or replace function public.anular_factura(p_factura_id uuid, p_motivo text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_rol      text := public.rol_actual();
  v_f        factura%rowtype;
  v_contrato uuid;
  v_saldo    numeric;
  v_mov_orig uuid;
  v_nuevo    uuid;
begin
  if v_rol not in ('admin','admin_ito') then
    raise exception 'Sin permiso para anular facturas';
  end if;
  if coalesce(btrim(p_motivo),'') = '' then
    raise exception 'El motivo de la anulación es obligatorio';
  end if;

  select * into v_f from factura where id = p_factura_id for update;
  if not found     then raise exception 'La factura no existe'; end if;
  if v_f.anulado   then raise exception 'La factura ya estaba anulada'; end if;

  -- 1) marcar la factura (dispara el trigger de bitácora -> 'anular')
  update factura
     set anulado = true, anulado_por = auth.uid(),
         anulado_motivo = p_motivo, anulado_en = now()
   where id = p_factura_id;

  -- 2) ubicar el descuento en el libro (por factura_id o por la compra 'FACT n')
  select coalesce(m.contrato_id, c.contrato_id), m.id
    into v_contrato, v_mov_orig
  from movimiento_saldo m
  left join compra c on c.id = m.compra_id
  where m.factura_id = p_factura_id
     or (c.solicitud_id = v_f.solicitud_id and c.n_oc = 'FACT '||v_f.numero)
  order by m.id desc
  limit 1;

  if v_contrato is null then
    -- la factura nunca se descontó del convenio: queda anulada, sin reverso
    insert into bitacora(actor_id, actor_nombre, entidad, entidad_id, solicitud_id, accion, motivo, monto)
    values (auth.uid(), public._actor_nombre(), 'convenio', p_factura_id, v_f.solicitud_id,
            'reversar_convenio', p_motivo, 0);
    return jsonb_build_object('reversado', false);
  end if;

  -- 3) bloquear los movimientos del contrato y calcular el saldo actual
  --    con la MISMA fórmula que la vista (fuente de la verdad).
  perform 1 from movimiento_saldo where contrato_id = v_contrato for update;
  select ct.monto_tope_anual
       + coalesce(sum(m.monto) filter (where m.tipo <> 'apertura'), 0)
    into v_saldo
  from contrato ct
  left join movimiento_saldo m on m.contrato_id = ct.id
  where ct.id = v_contrato
  group by ct.monto_tope_anual;

  -- 4) movimiento NUEVO de reverso (+monto_bruto). El original NO se borra.
  insert into movimiento_saldo(contrato_id, compra_id, factura_id, tipo, monto,
         saldo_resultante, reversa_de, motivo, creado_por, fecha)
  values (v_contrato, null, p_factura_id, 'reverso', v_f.monto_bruto,
          coalesce(v_saldo,0) + v_f.monto_bruto, v_mov_orig, p_motivo, auth.uid(), current_date)
  returning id into v_nuevo;

  update movimiento_saldo set anulado = true where id = v_mov_orig;
  update compra set anulado = true
   where id = (select compra_id from movimiento_saldo where id = v_mov_orig);

  -- 5) bitácora del impacto en el convenio
  insert into bitacora(actor_id, actor_nombre, entidad, entidad_id, solicitud_id, accion, motivo, monto, detalle)
  values (auth.uid(), public._actor_nombre(), 'convenio', p_factura_id, v_f.solicitud_id,
          'reversar_convenio', p_motivo, v_f.monto_bruto,
          jsonb_build_object('movimiento_original', v_mov_orig, 'movimiento_reverso', v_nuevo));

  return jsonb_build_object('reversado', true,
                            'saldo', coalesce(v_saldo,0) + v_f.monto_bruto,
                            'movimiento_reverso', v_nuevo);
end $$;

grant execute on function public.anular_factura(uuid, text) to authenticated;

commit;

-- PRUEBA: anula la factura mal digitada desde la pantalla del expediente; debe
-- decir que se revirtió el convenio y el saldo debe subir por el monto bruto.
