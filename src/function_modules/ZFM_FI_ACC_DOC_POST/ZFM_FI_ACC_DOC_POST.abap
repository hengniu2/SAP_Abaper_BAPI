FUNCTION zfm_fi_acc_doc_post.
*"----------------------------------------------------------------------
*" Accounting document wrapper for BAPI_ACC_DOCUMENT_POST
*" Function Group: ZFG_FI
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_documentheader)      TYPE bapiache09
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_obj_type)            TYPE bapiache09-obj_type
    VALUE(ev_obj_key)             TYPE bapiache09-obj_key
    VALUE(ev_obj_sys)             TYPE bapiache09-obj_sys
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_accountgl                  TYPE bapiacgl09 OPTIONAL
    it_accountpayable             TYPE bapiacap09 OPTIONAL
    it_accountreceivable          TYPE bapiacar09 OPTIONAL
    it_accounttax                 TYPE bapiactx09 OPTIONAL
    it_currencyamount             TYPE bapiaccr09 OPTIONAL
    it_criteria                   TYPE bapiaccri09 OPTIONAL
    it_extension2                 TYPE bapiparex OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_obj_type, ev_obj_key, ev_obj_sys, ev_success, et_return.

  CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
    EXPORTING
      documentheader = is_documentheader
      testrun        = iv_testrun
    IMPORTING
      obj_type       = ev_obj_type
      obj_key        = ev_obj_key
      obj_sys        = ev_obj_sys
    TABLES
      return         = et_return
      accountgl      = it_accountgl
      accountpayable = it_accountpayable
      accountreceivable = it_accountreceivable
      accounttax     = it_accounttax
      currencyamount = it_currencyamount
      criteria       = it_criteria
      extension2     = it_extension2.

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
