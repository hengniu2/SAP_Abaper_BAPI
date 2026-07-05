*&---------------------------------------------------------------------*
*& Report ZTEST_MM_PO_EXCEL
*& Test program: Purchase Order upload via ZFM_MM_PO_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_mm_po_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row     TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_header  TYPE bapimepoheader.
  DATA ls_headerx TYPE bapimepoheaderx.
  DATA ls_item    TYPE bapimepoitem.
  DATA ls_itemx   TYPE bapimepoitemx.
  DATA lt_items   TYPE TABLE OF bapimepoitem.
  DATA lt_itemsx  TYPE TABLE OF bapimepoitemx.
  DATA lt_return  TYPE bapiret2_t.
  DATA lv_po      TYPE bapimepoheader-po_number.
  DATA lv_success TYPE abap_bool.
  DATA lv_val     TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_header, ls_headerx, lt_items, lt_itemsx, lt_return, lv_po, lv_success.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'COMP_CODE' ).
    ls_header-comp_code = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_TYPE' ).
    ls_header-doc_type = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'VENDOR' ).
    ls_header-vendor = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PURCH_ORG' ).
    ls_header-purch_org = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PUR_GROUP' ).
    ls_header-pur_group = lv_val.

    ls_headerx-comp_code = 'X'.
    ls_headerx-doc_type = 'X'.
    ls_headerx-vendor = 'X'.
    ls_headerx-purch_org = 'X'.
    ls_headerx-pur_group = 'X'.

    CLEAR ls_item.
    ls_item-po_item = '00010'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'MATERIAL' ).
    ls_item-material = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PLANT' ).
    ls_item-plant = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'QUANTITY' ).
    ls_item-quantity = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PO_UNIT' ).
    ls_item-po_unit = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'NET_PRICE' ).
    ls_item-net_price = lv_val.
    APPEND ls_item TO lt_items.

    CLEAR ls_itemx.
    ls_itemx-po_item = '00010'.
    ls_itemx-material = 'X'.
    ls_itemx-plant = 'X'.
    ls_itemx-quantity = 'X'.
    ls_itemx-po_unit = 'X'.
    ls_itemx-net_price = 'X'.
    APPEND ls_itemx TO lt_itemsx.

    CALL FUNCTION 'ZFM_MM_PO_CREATE'
      EXPORTING
        is_poheader  = ls_header
        is_poheaderx = ls_headerx
      IMPORTING
        ev_purchaseorder = lv_po
        ev_success       = lv_success
      TABLES
        it_poitem  = lt_items
        it_poitemx = lt_itemsx
        et_return  = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_po lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
