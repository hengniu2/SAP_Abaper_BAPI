FUNCTION zfm_mm_invoice_create.
*"----------------------------------------------------------------------
*" Incoming invoice wrapper for BAPI_INCOMINGINVOICE_CREATE
*" Function Group: ZFG_MM
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_headerdata)          TYPE bapi_incinv_create_header
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_invoicedocnumber)      TYPE bapi_incinv_create_header-invoicedocnumber
    VALUE(ev_fiscalyear)            TYPE bapi_incinv_create_header-fiscalyear
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_itemdata                   TYPE bapi_incinv_create_item OPTIONAL
    it_glaccountdata              TYPE bapi_incinv_create_gl_account OPTIONAL
    it_taxdata                    TYPE bapi_incinv_create_tax OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_invoicedocnumber, ev_fiscalyear, ev_success, et_return.

  CALL FUNCTION 'BAPI_INCOMINGINVOICE_CREATE'
    EXPORTING
      headerdata       = is_headerdata
      testrun          = iv_testrun
    IMPORTING
      invoicedocnumber = ev_invoicedocnumber
      fiscalyear       = ev_fiscalyear
    TABLES
      return           = et_return
      itemdata         = it_itemdata
      glaccountdata    = it_glaccountdata
      taxdata          = it_taxdata.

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
