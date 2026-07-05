FUNCTION zfm_pp_prodordconf_create.
*"----------------------------------------------------------------------
*" Production order confirmation wrapper for BAPI_PRODORDCONF_CREATE_TT
*" Function Group: ZFG_PP
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_timedticket)         TYPE bapi_pp_timeticket
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_conf_no)             TYPE bapi_pp_conf_key-conf_no
    VALUE(ev_conf_cnt)            TYPE bapi_pp_conf_key-conf_cnt
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_timedticket                TYPE bapi_pp_timeticket OPTIONAL
    it_goodsmovements             TYPE bapi2017_gm_item_create OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success     TYPE abap_bool.
  DATA lt_timetickets TYPE TABLE OF bapi_pp_timeticket.

  CLEAR: ev_conf_no, ev_conf_cnt, ev_success, et_return.

  IF it_timedticket IS NOT INITIAL.
    lt_timetickets = it_timedticket.
  ELSE.
    APPEND is_timedticket TO lt_timetickets.
  ENDIF.

  CALL FUNCTION 'BAPI_PRODORDCONF_CREATE_TT'
    EXPORTING
      testrun = iv_testrun
    IMPORTING
      conf_no  = ev_conf_no
      conf_cnt = ev_conf_cnt
    TABLES
      return         = et_return
      timetickets    = lt_timetickets
      goodsmovements = it_goodsmovements.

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
