*&---------------------------------------------------------------------*
*& Report ZTEST_SD_SO_EXCEL
*& Test program: Sales Order upload via ZFM_SD_SO_CREATE
*&---------------------------------------------------------------------*
REPORT ztest_sd_so_excel.

INCLUDE ztest_bapi_excel_common.

START-OF-SELECTION.
  PERFORM run.

FORM run.
  DATA ls_row        TYPE zcl_excel_upload_helper=>ty_upload_row.
  DATA ls_header     TYPE bapisdh1.
  DATA ls_headerx    TYPE bapisdh1x.
  DATA ls_item       TYPE bapisdit.
  DATA ls_itemx      TYPE bapisditx.
  DATA ls_partner    TYPE bapiparnr.
  DATA ls_schedule   TYPE bapischdl.
  DATA ls_schedulex  TYPE bapischdlx.
  DATA lt_items      TYPE TABLE OF bapisdit.
  DATA lt_itemsx     TYPE TABLE OF bapisditx.
  DATA lt_partners   TYPE TABLE OF bapiparnr.
  DATA lt_schedules  TYPE TABLE OF bapischdl.
  DATA lt_schedulesx TYPE TABLE OF bapischdlx.
  DATA lt_return     TYPE bapiret2_t.
  DATA lv_salesdoc   TYPE bapisdhead-salesdocument.
  DATA lv_success    TYPE abap_bool.
  DATA lv_val        TYPE string.

  PERFORM upload_file.

  LOOP AT gt_rows INTO ls_row.
    CLEAR: ls_header, ls_headerx, lt_items, lt_itemsx, lt_partners,
           lt_schedules, lt_schedulesx, lt_return, lv_salesdoc, lv_success.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DOC_TYPE' ).
    ls_header-doc_type = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'SALES_ORG' ).
    ls_header-sales_org = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DISTR_CHAN' ).
    ls_header-distr_chan = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'DIVISION' ).
    ls_header-division = lv_val.

    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PURCH_NO_C' ).
    ls_header-purch_no_c = lv_val.

    ls_headerx-updateflag = 'I'.
    ls_headerx-doc_type = 'X'.
    ls_headerx-sales_org = 'X'.
    ls_headerx-distr_chan = 'X'.
    ls_headerx-division = 'X'.
    ls_headerx-purch_no_c = 'X'.

    CLEAR ls_item.
    ls_item-itm_number = '000010'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'MATERIAL' ).
    ls_item-material = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'PLANT' ).
    ls_item-plant = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'TARGET_QTY' ).
    ls_item-target_qty = lv_val.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'TARGET_QU' ).
    ls_item-target_qu = lv_val.
    APPEND ls_item TO lt_items.

    CLEAR ls_itemx.
    ls_itemx-itm_number = '000010'.
    ls_itemx-updateflag = 'I'.
    ls_itemx-material = 'X'.
    ls_itemx-plant = 'X'.
    ls_itemx-target_qty = 'X'.
    ls_itemx-target_qu = 'X'.
    APPEND ls_itemx TO lt_itemsx.

    CLEAR ls_partner.
    ls_partner-partn_role = 'AG'.
    lv_val = zcl_excel_upload_helper=>get_value(
      it_header = gt_header is_row = ls_row iv_column = 'SOLD_TO' ).
    ls_partner-partn_numb = lv_val.
    APPEND ls_partner TO lt_partners.

    CLEAR ls_schedule.
    ls_schedule-itm_number = '000010'.
    ls_schedule-sched_line = '0001'.
    ls_schedule-req_qty = ls_item-target_qty.
    APPEND ls_schedule TO lt_schedules.

    CLEAR ls_schedulex.
    ls_schedulex-itm_number = '000010'.
    ls_schedulex-sched_line = '0001'.
    ls_schedulex-updateflag = 'I'.
    ls_schedulex-req_qty = 'X'.
    APPEND ls_schedulex TO lt_schedulesx.

    CALL FUNCTION 'ZFM_SD_SO_CREATE'
      EXPORTING
        is_order_header_in  = ls_header
        is_order_header_inx = ls_headerx
      IMPORTING
        ev_salesdocument    = lv_salesdoc
        ev_success          = lv_success
      TABLES
        it_order_items_in      = lt_items
        it_order_items_inx     = lt_itemsx
        it_order_partners      = lt_partners
        it_order_schedules_in  = lt_schedules
        it_order_schedules_inx = lt_schedulesx
        et_return              = lt_return
      EXCEPTIONS
        bapi_error = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      PERFORM append_log_from_return USING ls_row-row_no 'S' lv_salesdoc lt_return.
    ELSE.
      PERFORM append_log_from_return USING ls_row-row_no 'E' '' lt_return.
    ENDIF.
  ENDLOOP.

  PERFORM display_log_alv.
ENDFORM.
