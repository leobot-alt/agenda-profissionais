-- Cacheia auth.uid() como initplan nas policies do escopo por atribuição.
-- O acesso funcional é idêntico ao da migração anterior.
DROP POLICY IF EXISTS controller_subpages_select_controller
  ON public.controller_subpages;

CREATE POLICY controller_subpages_select_controller
  ON public.controller_subpages
  FOR SELECT
  TO authenticated
  USING (
    private.current_rh_has_permission('controller_ver')
    AND (
      NOT EXISTS (
        SELECT 1
        FROM public.usuarios_rh AS u
        WHERE u.auth_user_id = (SELECT auth.uid())
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR responsavel_auth_id = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS controller_page_records_select_controller
  ON public.controller_page_records;

CREATE POLICY controller_page_records_select_controller
  ON public.controller_page_records
  FOR SELECT
  TO authenticated
  USING (
    private.current_rh_has_permission('controller_ver')
    AND (
      NOT EXISTS (
        SELECT 1
        FROM public.usuarios_rh AS u
        WHERE u.auth_user_id = (SELECT auth.uid())
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = (SELECT auth.uid())
      )
    )
  );

DROP POLICY IF EXISTS controller_page_records_update_controller
  ON public.controller_page_records;

CREATE POLICY controller_page_records_update_controller
  ON public.controller_page_records
  FOR UPDATE
  TO authenticated
  USING (
    private.current_rh_has_permission('controller_status_atual_editar')
    AND (
      NOT EXISTS (
        SELECT 1
        FROM public.usuarios_rh AS u
        WHERE u.auth_user_id = (SELECT auth.uid())
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = (SELECT auth.uid())
      )
    )
  )
  WITH CHECK (
    private.current_rh_has_permission('controller_status_atual_editar')
    AND (
      NOT EXISTS (
        SELECT 1
        FROM public.usuarios_rh AS u
        WHERE u.auth_user_id = (SELECT auth.uid())
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = (SELECT auth.uid())
      )
    )
  );
