-- TIMBÓ Agenda · Personal visible para educadores en solo lectura.
-- Ejecutar una vez en Supabase (SQL Editor). No cambia ningún permiso de escritura:
-- la planilla la sigue modificando solo Dirección.

-- 1) Nombres de los funcionarios: los puede leer cualquier integrante activo del centro.
create policy "personal_lectura_equipo" on public.funcionarios
  for select to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = auth.uid() and ur.centro_id = funcionarios.centro_id and ur.activo
  ));

-- 2) Planilla de turnos: vista de lectura SIN el motivo de la ausencia ni las notas.
--    (Solo dice si la persona viene o no; "licencia", "certificación médica", etc. quedan para Dirección.)
create or replace view public.turnos_personal_lectura as
  select t.id, t.centro_id, t.fecha, t.turno, t.funcionario_id,
         (t.ausencia is not null) as ausente, t.cubre_a, t.horario
  from public.turnos_personal t
  where exists (
    select 1 from public.user_roles ur
    where ur.user_id = auth.uid() and ur.centro_id = t.centro_id and ur.activo
  );

revoke all on public.turnos_personal_lectura from anon, authenticated;
grant select on public.turnos_personal_lectura to authenticated;

-- notas_personal y registro_personal no se tocan: siguen siendo solo de Dirección.
