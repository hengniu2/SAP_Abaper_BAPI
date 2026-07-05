*&---------------------------------------------------------------------*
*& Report ZTEST_PP_PRODORDCONF_EXCEL
*& Test program: Production order confirmation via ZFM_PP_PRODORDCONF_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_pp_prodordconf_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row        TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_timeticket TYPE bapi_pp_timeticket.
  DATA lt_return     TYPE bapiret2_t.
  DATA lv_conf_no    TYPE bapi_pp_conf_key-conf_no.
  DATA lv_conf_cnt   TYPE bapi_pp_conf_key-conf_cnt.
  DATA lv_success    TYPE abap_bool.
  DATA lv_val        TYPE string.
  DATA lv_doc        TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_timeticket, lt_return, lv_conf_no, lv_conf_cnt, lv_success, lv_doc.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ORDERID' ).
    ls_timeticket-orderid = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'OPERATION' ).
    ls_timeticket-operation = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'YIELD' ).
    ls_timeticket-yield = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'POSTG_DATE' ).
    ls_timeticket-postg_date = lv_val.

    CALL FUNCTION 'ZFM_PP_PRODORDCONF_CREATE'
      EXPORTING
        is_timedticket = ls_timeticket
      IMPORTING
        ev_conf_no     = lv_conf_no
        ev_conf_cnt    = lv_conf_cnt
        ev_success     = lv_success
      TABLES
        et_return = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    CONCATENATE lv_conf_no lv_conf_cnt INTO lv_doc SEPARATED BY '/'.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_doc lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
