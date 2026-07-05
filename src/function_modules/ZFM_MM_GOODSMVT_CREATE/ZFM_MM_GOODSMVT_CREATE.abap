FUNCTION zfm_mm_goodsmvt_create.
*"----------------------------------------------------------------------
*" Goods movement wrapper for BAPI_GOODSMVT_CREATE
*" Function Group: ZFG_MM
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_goodsmvt_header)     TYPE bapi2017_gm_head_01
    VALUE(is_goodsmvt_code)       TYPE bapi2017_gm_code OPTIONAL
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_materialdocument)    TYPE bapi2017_gm_head_ret-mat_doc
    VALUE(ev_matdocumentyear)       TYPE bapi2017_gm_head_ret-doc_year
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_goodsmvt_item              TYPE bapi2017_gm_item_create
    et_goodsmvt_serialnumber      TYPE bapi2017_gm_serialnumber OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_materialdocument, ev_matdocumentyear, ev_success, et_return.

  CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
    EXPORTING
      goodsmvt_header = is_goodsmvt_header
      goodsmvt_code   = is_goodsmvt_code
      testrun         = iv_testrun
    IMPORTING
      materialdocument = ev_materialdocument
      matdocumentyear  = ev_matdocumentyear
    TABLES
      return              = et_return
      goodsmvt_item       = it_goodsmvt_item
      goodsmvt_serialnumber = et_goodsmvt_serialnumber.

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
