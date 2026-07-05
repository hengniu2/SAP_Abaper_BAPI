*&---------------------------------------------------------------------*
*& Report ZTEST_SD_BILLING_EXCEL
*& Test program: Billing document upload via ZFM_SD_BILLING_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_sd_billing_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row      TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_bill_hdr  TYPE bapibillingdatain.
  DATA ls_bill_item TYPE bapibillingdocitems.
  DATA lt_bill_items TYPE TABLE OF bapibillingdocitems.
  DATA lt_return    TYPE bapiret2_t.
  DATA lv_billdoc   TYPE bapibillingdocnumber.
  DATA lv_success   TYPE abap_bool.
  DATA lv_val       TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_bill_hdr, lt_bill_items, lt_return, lv_billdoc, lv_success.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'BILL_DATE' ).
    ls_bill_hdr-bill_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'REF_DOC' ).
    ls_bill_hdr-ref_doc = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'REF_DOC_CA' ).
    ls_bill_hdr-ref_doc_ca = lv_val.

    CLEAR ls_bill_item.
    ls_bill_item-ref_doc = ls_bill_hdr-ref_doc.
    ls_bill_item-ref_doc_ca = ls_bill_hdr-ref_doc_ca.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'REF_ITEM' ).
    ls_bill_item-ref_item = lv_val.
    APPEND ls_bill_item TO lt_bill_items.

    CALL FUNCTION 'ZFM_SD_BILLING_CREATE'
      EXPORTING
        is_billingdatain = ls_bill_hdr
      IMPORTING
        ev_billingdocument = lv_billdoc
        ev_success         = lv_success
      TABLES
        it_billingdocitems = lt_bill_items
        et_return          = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_billdoc lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
