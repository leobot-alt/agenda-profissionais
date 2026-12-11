-- A página Gerador de Recibo e seus dados ficam restritos ao perfil Administrador geral.
-- Preserva a regra existente: cada administrador vê/exclui os próprios recibos;
-- a conta raiz adm@adm.com também conserva o acesso global.
DROP POLICY IF EXISTS recibos_gerados_select_own_or_admin
  ON public.recibos_gerados;

CREATE POLICY recibos_gerados_select_own_or_admin
  ON public.recibos_gerados
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.usuarios_rh AS u
      WHERE u.auth_user_id = (SELECT auth.uid())
        AND u.ativo IS TRUE
        AND u.removido IS FALSE
        AND lower(btrim(coalesce(u.perfil, ''))) = 'administrador_geral'
    )
    AND (
      created_by = (SELECT auth.uid())
      OR lower(coalesce((SELECT auth.jwt() ->> 'email'), '')) = 'adm@adm.com'
    )
  );

DROP POLICY IF EXISTS recibos_gerados_insert_own
  ON public.recibos_gerados;

CREATE POLICY recibos_gerados_insert_own
  ON public.recibos_gerados
  FOR INSERT
  TO authenticated
  WITH CHECK (
    created_by = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.usuarios_rh AS u
      WHERE u.auth_user_id = (SELECT auth.uid())
        AND u.ativo IS TRUE
        AND u.removido IS FALSE
        AND lower(btrim(coalesce(u.perfil, ''))) = 'administrador_geral'
    )
  );

DROP POLICY IF EXISTS recibos_gerados_delete_own_or_admin
  ON public.recibos_gerados;

CREATE POLICY recibos_gerados_delete_own_or_admin
  ON public.recibos_gerados
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.usuarios_rh AS u
      WHERE u.auth_user_id = (SELECT auth.uid())
        AND u.ativo IS TRUE
        AND u.removido IS FALSE
        AND lower(btrim(coalesce(u.perfil, ''))) = 'administrador_geral'
    )
    AND (
      created_by = (SELECT auth.uid())
      OR lower(coalesce((SELECT auth.jwt() ->> 'email'), '')) = 'adm@adm.com'
    )
  );
