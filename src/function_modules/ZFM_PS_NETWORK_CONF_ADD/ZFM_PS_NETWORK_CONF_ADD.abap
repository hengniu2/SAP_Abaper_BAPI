FUNCTION zfm_ps_network_conf_add.
*"----------------------------------------------------------------------
*" PS network confirmation wrapper for BAPI_NETWORK_CONF_ADD
*" Function Group: ZFG_PS
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_confirmation)        TYPE bapi_network_conf
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_conf_no)             TYPE bapi_network_conf-conf_no
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_conf_no, ev_success, et_return.

  CALL FUNCTION 'BAPI_NETWORK_CONF_ADD'
    EXPORTING
      confirmation = is_confirmation
      testrun      = iv_testrun
    IMPORTING
      conf_no      = ev_conf_no
    TABLES
      return       = et_return.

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
