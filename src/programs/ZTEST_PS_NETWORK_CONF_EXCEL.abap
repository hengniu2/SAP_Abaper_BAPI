*&---------------------------------------------------------------------*
*& Report ZTEST_PS_NETWORK_CONF_EXCEL
*& Test program: PS network confirmation via ZFM_PS_NETWORK_CONF_ADD
*&---------------------------------------------------------------------*
REPORT ztest_ps_network_conf_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row         TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_confirmation TYPE bapi_network_conf.
  DATA lt_return      TYPE bapiret2_t.
  DATA lv_conf_no      TYPE bapi_network_conf-conf_no.
  DATA lv_success      TYPE abap_bool.
  DATA lv_val          TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_confirmation, lt_return, lv_conf_no, lv_success.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'NETWORK' ).
    ls_confirmation-network = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ACTIVITY' ).
    ls_confirmation-activity = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'CONFIRMATION' ).
    ls_confirmation-confirmation = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'POSTG_DATE' ).
    ls_confirmation-postg_date = lv_val.

    CALL FUNCTION 'ZFM_PS_NETWORK_CONF_ADD'
      EXPORTING
        is_confirmation = ls_confirmation
      IMPORTING
        ev_conf_no      = lv_conf_no
        ev_success      = lv_success
      TABLES
        et_return = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_conf_no lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
