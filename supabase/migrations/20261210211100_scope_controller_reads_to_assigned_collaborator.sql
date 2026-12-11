-- Colaboradores podem consultar somente as subpáginas atribuídas à própria conta.
-- Outros perfis mantêm o escopo já concedido por controller_ver.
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
        WHERE u.auth_user_id = auth.uid()
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR responsavel_auth_id = auth.uid()
    )
  );

-- Os registros seguem o mesmo escopo da subpágina responsável.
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
        WHERE u.auth_user_id = auth.uid()
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = auth.uid()
      )
    )
  );

-- O perfil Colaborador também só pode atualizar status dentro da própria atribuição.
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
        WHERE u.auth_user_id = auth.uid()
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = auth.uid()
      )
    )
  )
  WITH CHECK (
    private.current_rh_has_permission('controller_status_atual_editar')
    AND (
      NOT EXISTS (
        SELECT 1
        FROM public.usuarios_rh AS u
        WHERE u.auth_user_id = auth.uid()
          AND u.ativo IS TRUE
          AND u.removido IS FALSE
          AND lower(btrim(coalesce(u.perfil, ''))) = 'colaborador'
      )
      OR EXISTS (
        SELECT 1
        FROM public.controller_subpages AS p
        WHERE p.id = controller_page_records.page_id
          AND p.responsavel_auth_id = auth.uid()
      )
    )
  );
