REPORT zjcrsouza_dojo1.

*-----------------------------------------------------------------------
" gestor, status, recursos, datas de entrega
*-----------------------------------------------------------------------

TABLES sscrfields.

TYPES: BEGIN OF ty_alv,
         responsavel      TYPE zjcrsouza_ativid-responsavel,
         status           TYPE zjcrsouza_ativid-status,
         recursos         TYPE zjcrsouza_ativid-recursos,
         data_finalizacao TYPE zjcrsouza_ativid-data_finalizacao,
       END OF ty_alv.

DATA: it_ativid     TYPE TABLE OF zjcrsouza_ativid,
      s_fieldcat TYPE slis_fieldcat_alv,
      t_fieldcat TYPE slis_t_fieldcat_alv.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_id     TYPE zjcrsouza_ativid-id_gestor,
              p_status TYPE zjcrsouza_ativid-status,
              p_recurs TYPE zjcrsouza_ativid-recursos,
              p_dataf  TYPE zjcrsouza_ativid-data_finalizacao.

  SELECTION-SCREEN SKIP 1.

  SELECTION-SCREEN BEGIN OF LINE.
    SELECTION-SCREEN POSITION 25.
    SELECTION-SCREEN PUSHBUTTON (20) gv_bot1 USER-COMMAND consultar.
    SELECTION-SCREEN PUSHBUTTON (20) gv_bot2 USER-COMMAND agenda.
  SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK b1.

INITIALIZATION.
  gv_bot1 = 'Consultar atividades'.
  gv_bot2 = 'Agenda'.

AT SELECTION-SCREEN.
  CASE sy-ucomm.
    WHEN 'CONSULTAR'.
      PERFORM f_consultar.
    WHEN 'AGENDA'.
      PERFORM f_agenda.
  ENDCASE.


  "--------------------------------------------------------------
  " FORM f_consultar
  "--------------------------------------------------------------
FORM f_consultar.
  IF p_id IS NOT INITIAL.
    SELECT *
      FROM zjcrsouza_ativid
      INTO TABLE it_ativid
      WHERE id_gestor       = p_id.

    IF sy-subrc = 0.
      PERFORM f_monta_saida.

      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          it_fieldcat   = t_fieldcat
        TABLES
          t_outtab      = it_ativid
        EXCEPTIONS
          program_error = 1
          OTHERS        = 2.

      IF sy-subrc <> 0.
        MESSAGE 'Erro ao gerar o ALV' TYPE 'E'.
      ENDIF.
    ELSE.
      MESSAGE 'Nenhum dado encontrado com os filtros informados' TYPE 'I'.
    ENDIF.
  ELSE.
    MESSAGE 'Insira o ID do Gestor responsável' TYPE 'E'.
  ENDIF.
ENDFORM.

"--------------------------------------------------------------
" FORM f_monta_saida
"--------------------------------------------------------------
FORM f_monta_saida .
  PERFORM f_monta_fieldcat USING 'ID_GESTOR'       'Gestor'                 0.
  PERFORM f_monta_fieldcat USING 'TITULO'          'Título da atividade'    1.
  PERFORM f_monta_fieldcat USING 'DETALHAMENTO'    'Detalhamento'           2.
  PERFORM f_monta_fieldcat USING 'STATUS'          'Status'                 3.
  PERFORM f_monta_fieldcat USING 'DATA_FINALIZACAO' 'Data de finalização'   4.
  PERFORM f_monta_fieldcat USING 'RECURSOS'        'Recursos'               5.
ENDFORM.

"--------------------------------------------------------------
" FORM f_monta_fieldcat
"--------------------------------------------------------------
FORM f_monta_fieldcat  USING i_fname TYPE slis_fieldname
                             i_ftext TYPE string
                             i_fpos  TYPE i.

  CLEAR s_fieldcat.
  s_fieldcat-fieldname = i_fname.
  s_fieldcat-seltext_m = i_ftext.
  s_fieldcat-col_pos   = i_fpos.

  APPEND s_fieldcat TO t_fieldcat.
ENDFORM.

FORM f_agenda .
  DATA lv_view TYPE viewname VALUE 'ZJCRSOUZA_ATIVID'.

  CALL FUNCTION 'VIEW_MAINTENANCE_CALL'
    EXPORTING
      action                       = 'U'          " A = Display, U = Update, S = Insert
      view_name                    = lv_view
    EXCEPTIONS
      client_reference             = 1
      foreign_lock                 = 2
      invalid_action               = 3
      no_clientindep_auth          = 4
      no_database_function         = 5
      no_editor_function           = 6
      no_show_auth                 = 7
      no_tvdir_entry               = 8
      no_upd_auth                  = 9
      only_show_allowed            = 10
      system_failure               = 11
      unknown_field_in_dba_sellist = 12
      view_not_found               = 13
      maintenance_prohibited       = 14
      OTHERS                       = 15.

  IF sy-subrc <> 0.
    MESSAGE |Erro ao abrir manutenção da view { lv_view }| TYPE 'E'.
  ENDIF.
ENDFORM.
