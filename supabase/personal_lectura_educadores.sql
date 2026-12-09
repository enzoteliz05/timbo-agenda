-- TIMBÓ Agenda · Personal visible para educadores en solo lectura.
-- Ya aplicado en Supabase el 09/12/2026 (migración personal_lectura_educadores). Queda aquí como referencia.
-- No cambia ningún permiso de escritura: la planilla la sigue modificando solo Dirección.

-- 1) Nombres de funcionarios: lectura para cualquier integrante activo del centro.
create policy func_lectura_equipo on public.funcionarios
  for select to authenticated
  using (public.is_member(auth.uid(), centro_id));

-- 2) Planilla de turnos: vista de lectura sin motivo de ausencia ni notas.
create view public.turnos_personal_lectura as
  select t.id, t.centro_id, t.fecha, t.turno, t.funcionario_id,
         (t.ausencia is not null) as ausente, t.cubre_a, t.horario
  from public.turnos_personal t
  where public.is_member(auth.uid(), t.centro_id);

revoke all on public.turnos_personal_lectura from public, anon, authenticated;
grant select on public.turnos_personal_lectura to authenticated;

-- notas_personal y registro_personal no se tocan: siguen siendo solo de Dirección.
