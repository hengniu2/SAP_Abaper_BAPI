FUNCTION zfm_sd_billing_create.
*"----------------------------------------------------------------------
*" Billing document creation wrapper for BAPI_BILLINGDOC_CREATE
*" Function Group: ZFG_SD
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_billingdatain)       TYPE bapibillingdatain
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_billingdocument)     TYPE bapibillingdocnumber
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_billingdocitems            TYPE bapibillingdocitems OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_billingdocument, ev_success, et_return.

  CALL FUNCTION 'BAPI_BILLINGDOC_CREATE'
    EXPORTING
      billingdatain     = is_billingdatain
      testrun           = iv_testrun
    IMPORTING
      billingdocument   = ev_billingdocument
    TABLES
      return            = et_return
      billingdocitems   = it_billingdocitems.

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
