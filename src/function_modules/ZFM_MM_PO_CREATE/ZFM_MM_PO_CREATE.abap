FUNCTION zfm_mm_po_create.
*"----------------------------------------------------------------------
*" Purchase Order creation wrapper for BAPI_PO_CREATE1
*" Function Group: ZFG_MM
*"----------------------------------------------------------------------
  IMPORTING
    VALUE(is_poheader)            TYPE bapimepoheader
    VALUE(is_poheaderx)           TYPE bapimepoheaderx OPTIONAL
    VALUE(iv_testrun)             TYPE bapi_test OPTIONAL
    VALUE(iv_no_commit)           TYPE abap_bool OPTIONAL
  EXPORTING
    VALUE(ev_purchaseorder)       TYPE bapimepoheader-po_number
    VALUE(ev_success)             TYPE abap_bool
  TABLES
    it_poitem                     TYPE bapimepoitem OPTIONAL
    it_poitemx                    TYPE bapimepoitemx OPTIONAL
    it_poschedule                 TYPE bapimeposchedule OPTIONAL
    it_poschedulex                TYPE bapimeposchedulex OPTIONAL
    it_poaccount                  TYPE bapimepoaccount OPTIONAL
    it_poaccountx                 TYPE bapimepoaccountx OPTIONAL
    it_potextheader               TYPE bapimepotext OPTIONAL
    it_potextitem                 TYPE bapimepotext OPTIONAL
    et_return                     TYPE bapiret2_t
  EXCEPTIONS
    bapi_error.

  DATA lv_success TYPE abap_bool.

  CLEAR: ev_purchaseorder, ev_success, et_return.

  CALL FUNCTION 'BAPI_PO_CREATE1'
    EXPORTING
      poheader     = is_poheader
      poheaderx    = is_poheaderx
      testrun      = iv_testrun
    IMPORTING
      exppurchaseorder = ev_purchaseorder
    TABLES
      return       = et_return
      poitem       = it_poitem
      poitemx      = it_poitemx
      poschedule   = it_poschedule
      poschedulex  = it_poschedulex
      poaccount    = it_poaccount
      poaccountx   = it_poaccountx
      potextheader = it_potextheader
      potextitem   = it_potextitem.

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
