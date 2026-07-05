*&---------------------------------------------------------------------*
*& Report ZTEST_MM_GOODSMVT_EXCEL
*& Test program: Goods movement upload via ZFM_MM_GOODSMVT_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_mm_goodsmvt_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row     TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_gm_hdr  TYPE bapi2017_gm_head_01.
  DATA ls_gm_code TYPE bapi2017_gm_code.
  DATA ls_gm_item TYPE bapi2017_gm_item_create.
  DATA lt_gm_item TYPE TABLE OF bapi2017_gm_item_create.
  DATA lt_return  TYPE bapiret2_t.
  DATA lv_matdoc  TYPE bapi2017_gm_head_ret-mat_doc.
  DATA lv_docyear TYPE bapi2017_gm_head_ret-doc_year.
  DATA lv_success TYPE abap_bool.
  DATA lv_val     TYPE string.
  DATA lv_doc     TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_gm_hdr, ls_gm_code, lt_gm_item, lt_return,
           lv_matdoc, lv_docyear, lv_success, lv_doc.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PSTNG_DATE' ).
    ls_gm_hdr-pstng_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_DATE' ).
    ls_gm_hdr-doc_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PR_UNAME' ).
    ls_gm_hdr-pr_uname = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'HEADER_TXT' ).
    ls_gm_hdr-header_txt = lv_val.

    ls_gm_code-gm_code = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'GM_CODE' ).

    CLEAR ls_gm_item.
    ls_gm_item-material = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'MATERIAL' ).
    ls_gm_item-plant = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PLANT' ).
    ls_gm_item-stge_loc = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'STGE_LOC' ).
    ls_gm_item-move_type = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'MOVE_TYPE' ).
    ls_gm_item-entry_qnt = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ENTRY_QNT' ).
    ls_gm_item-entry_uom = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ENTRY_UOM' ).
    APPEND ls_gm_item TO lt_gm_item.

    CALL FUNCTION 'ZFM_MM_GOODSMVT_CREATE'
      EXPORTING
        is_goodsmvt_header = ls_gm_hdr
        is_goodsmvt_code   = ls_gm_code
      IMPORTING
        ev_materialdocument = lv_matdoc
        ev_matdocumentyear  = lv_docyear
        ev_success          = lv_success
      TABLES
        it_goodsmvt_item = lt_gm_item
        et_return        = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    CONCATENATE lv_matdoc lv_docyear INTO lv_doc SEPARATED BY '/'.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_doc lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
