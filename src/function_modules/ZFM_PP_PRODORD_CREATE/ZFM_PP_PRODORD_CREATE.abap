FUNCTION zfm_pp_prodord_create.
*"----------------------------------------------------------------------
*" Production order wrapper for BAPI_PRODORD_CREATE
*" Function Group: ZFG_PP
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_orderdata)           TYPE bapi_pp_order_create
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_order_number)        TYPE bapi_pp_order_create-order_number
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_component                  TYPE bapi_pp_comp OPTIONAL
    it_operation                  TYPE bapi_pp_op OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_order_number, ev_success, et_return.

  CALL FUNCTION 'BAPI_PRODORD_CREATE'
    EXPORTING
      orderdata    = is_orderdata
      testrun      = iv_testrun
    IMPORTING
      order_number = ev_order_number
    TABLES
      return       = et_return
      component    = it_component
      operation    = it_operation.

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
