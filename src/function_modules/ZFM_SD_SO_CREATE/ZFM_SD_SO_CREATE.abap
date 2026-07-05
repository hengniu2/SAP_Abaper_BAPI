FUNCTION zfm_sd_so_create.
*"----------------------------------------------------------------------
*"*" />
*" Sales Order creation wrapper for BAPI_SALESORDER_CREATEFROMDAT2
*" Function Group: ZFG_SD
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_order_header_in)     TYPE bapisdh1
    VALUE(is_order_header_inx)    TYPE bapisdh1x OPTIONAL
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_salesdocument)       TYPE bapisdhead-salesdocument
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_order_items_in             TYPE bapisdit OPTIONAL
    it_order_items_inx            TYPE bapisditx OPTIONAL
    it_order_partners             TYPE bapiparnr OPTIONAL
    it_order_schedules_in         TYPE bapischdl OPTIONAL
    it_order_schedules_inx        TYPE bapischdlx OPTIONAL
    it_order_conditions_in        TYPE bapicond OPTIONAL
    it_order_conditions_inx       TYPE bapicondx OPTIONAL
    it_order_text                 TYPE bapisdtext OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_salesdocument, ev_success, et_return.

  CALL FUNCTION 'BAPI_SALESORDER_CREATEFROMDAT2'
    EXPORTING
      order_header_in     = is_order_header_in
      order_header_inx    = is_order_header_inx
      testrun             = iv_testrun
    IMPORTING
      salesdocument       = ev_salesdocument
    TABLES
      return              = et_return
      order_items_in      = it_order_items_in
      order_items_inx     = it_order_items_inx
      order_partners      = it_order_partners
      order_schedules_in  = it_order_schedules_in
      order_schedules_inx = it_order_schedules_inx
      order_conditions_in = it_order_conditions_in
      order_conditions_inx = it_order_conditions_inx
      order_text          = it_order_text.

  PERFORM z_check_bapi_return USING et_return CHANGING lv_success.

  IF lv_success = abap_true AND iv_no_commit IS INITIAL AND iv_testrun IS INITIAL.
    PERFORM z_bapi_commit.
  ELSEIF lv_success = abap_false.
    PERFORM z_bapi_rollback.
  ENDIF.

  ev_success = lv_success.
  IF lv_success = abap_false.
    RAISE bapi_error.
  ENDIF.

ENDFUNCTION.
