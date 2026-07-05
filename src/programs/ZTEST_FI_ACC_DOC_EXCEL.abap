*&---------------------------------------------------------------------*
*& Report ZTEST_FI_ACC_DOC_EXCEL
*& Test program: FI accounting document upload via ZFM_FI_ACC_DOC_POST
*&---------------------------------------------------------------------*
REPORT ztest_fi_acc_doc_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row       TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_doc_hdr   TYPE bapiache09.
  DATA ls_gl        TYPE bapiacgl09.
  DATA ls_amount    TYPE bapiaccr09.
  DATA lt_gl        TYPE TABLE OF bapiacgl09.
  DATA lt_amount    TYPE TABLE OF bapiaccr09.
  DATA lt_return    TYPE bapiret2_t.
  DATA lv_obj_key   TYPE bapiache09-obj_key.
  DATA lv_success   TYPE abap_bool.
  DATA lv_val       TYPE string.
  DATA lv_doc_no    TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_doc_hdr, lt_gl, lt_amount, lt_return, lv_obj_key, lv_success, lv_doc_no.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'USERNAME' ).
    ls_doc_hdr-username = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'HEADER_TXT' ).
    ls_doc_hdr-header_txt = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'COMP_CODE' ).
    ls_doc_hdr-comp_code = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_DATE' ).
    ls_doc_hdr-doc_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PSTNG_DATE' ).
    ls_doc_hdr-pstng_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_TYPE' ).
    ls_doc_hdr-doc_type = lv_val.

    CLEAR ls_gl.
    ls_gl-itemno_acc = '0000000001'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'GL_ACCOUNT' ).
    ls_gl-gl_account = lv_val.
    APPEND ls_gl TO lt_gl.

    CLEAR ls_amount.
    ls_amount-itemno_acc = '0000000001'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'AMT_DOCCUR' ).
    ls_amount-amt_doccur = lv_val.
    ls_amount-currency = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'CURRENCY' ).
    APPEND ls_amount TO lt_amount.

    CALL FUNCTION 'ZFM_FI_ACC_DOC_POST'
      EXPORTING
        is_documentheader = ls_doc_hdr
      IMPORTING
        ev_obj_key        = lv_obj_key
        ev_success        = lv_success
      TABLES
        it_accountgl      = lt_gl
        it_currencyamount = lt_amount
        et_return         = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    lv_doc_no = lv_obj_key.
    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_doc_no lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
