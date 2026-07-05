*&---------------------------------------------------------------------*
*& Report ZTEST_MM_INVOICE_EXCEL
*& Test program: Incoming invoice upload via ZFM_MM_INVOICE_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_mm_invoice_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row     TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_header  TYPE bapi_incinv_create_header.
  DATA ls_item    TYPE bapi_incinv_create_item.
  DATA lt_items   TYPE TABLE OF bapi_incinv_create_item.
  DATA lt_return  TYPE bapiret2_t.
  DATA lv_invdoc  TYPE bapi_incinv_create_header-invoicedocnumber.
  DATA lv_fyear   TYPE bapi_incinv_create_header-fiscalyear.
  DATA lv_success TYPE abap_bool.
  DATA lv_val     TYPE string.
  DATA lv_doc     TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_header, lt_items, lt_return, lv_invdoc, lv_fyear, lv_success, lv_doc.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'INVOICE_IND' ).
    ls_header-invoice_ind = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_DATE' ).
    ls_header-doc_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PSTNG_DATE' ).
    ls_header-pstng_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'COMP_CODE' ).
    ls_header-comp_code = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'GROSS_AMOUNT' ).
    ls_header-gross_amount = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'CURRENCY' ).
    ls_header-currency = lv_val.

    CLEAR ls_item.
    ls_item-invoice_doc_item = '000001'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PO_NUMBER' ).
    ls_item-po_number = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PO_ITEM' ).
    ls_item-po_item = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ITEM_AMOUNT' ).
    ls_item-item_amount = lv_val.
    APPEND ls_item TO lt_items.

    CALL FUNCTION 'ZFM_MM_INVOICE_CREATE'
      EXPORTING
        is_headerdata = ls_header
      IMPORTING
        ev_invoicedocnumber = lv_invdoc
        ev_fiscalyear       = lv_fyear
        ev_success          = lv_success
      TABLES
        it_itemdata = lt_items
        et_return   = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    CONCATENATE lv_invdoc lv_fyear INTO lv_doc SEPARATED BY '/'.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_doc lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
