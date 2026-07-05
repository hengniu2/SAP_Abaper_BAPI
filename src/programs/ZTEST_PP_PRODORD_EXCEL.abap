*&---------------------------------------------------------------------*
*& Report ZTEST_PP_PRODORD_EXCEL
*& Test program: Production order upload via ZFM_PP_PRODORD_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_pp_prodord_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row     TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_order   TYPE bapi_pp_order_create.
  DATA lt_return  TYPE bapiret2_t.
  DATA lv_orderno TYPE bapi_pp_order_create-order_number.
  DATA lv_success TYPE abap_bool.
  DATA lv_val     TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_order, lt_return, lv_orderno, lv_success.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'MATERIAL' ).
    ls_order-material = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PLANT' ).
    ls_order-plant = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'ORDER_TYPE' ).
    ls_order-order_type = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'QUANTITY' ).
    ls_order-quantity = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'QUANTITY_UOM' ).
    ls_order-quantity_uom = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'BASIC_START_DATE' ).
    ls_order-basic_start_date = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'BASIC_END_DATE' ).
    ls_order-basic_end_date = lv_val.

    CALL FUNCTION 'ZFM_PP_PRODORD_CREATE'
      EXPORTING
        is_orderdata = ls_order
      IMPORTING
        ev_order_number = lv_orderno
        ev_success      = lv_success
      TABLES
        et_return = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_orderno lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
