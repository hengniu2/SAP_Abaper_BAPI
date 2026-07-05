*&---------------------------------------------------------------------*
*& Include          ZFG_COMMON_BAPI_UTIL
*& Shared BAPI commit, rollback, and return-table helpers
*& Function Group: ZFG_COMMON
*&---------------------------------------------------------------------*

FORM z_check_bapi_return
  USING    it_return TYPE bapiret2_t
  CHANGING cv_success TYPE abap_bool.

  DATA ls_return TYPE bapiret2.

  cv_success = abap_true.

  LOOP AT it_return INTO ls_return
    WHERE type CA 'EA'.
    cv_success = abap_false.
    EXIT.
  ENDLOOP.

ENDFORM.

FORM z_bapi_commit.

  DATA ls_return TYPE bapiret2.

  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait = 'X'
    IMPORTING
      return = ls_return.

ENDFORM.

FORM z_bapi_rollback.

  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.

ENDFORM.

FORM z_append_bapi_return
  USING    is_return TYPE bapiret2
  CHANGING ct_return TYPE bapiret2_t.

  APPEND is_return TO ct_return.

ENDFORM.

FORM z_set_return_message
  USING    iv_type    TYPE bapi_mtype
           iv_id      TYPE symsgid
           iv_number  TYPE symsgno
           iv_message TYPE string
  CHANGING ct_return  TYPE bapiret2_t.

  DATA ls_return TYPE bapiret2.

  CLEAR ls_return.
  ls_return-type       = iv_type.
  ls_return-id         = iv_id.
  ls_return-number     = iv_number.
  ls_return-message_v1 = iv_message(50).
  IF strlen( iv_message ) > 50.
    ls_return-message_v2 = iv_message+50(50).
  ENDIF.
  IF strlen( iv_message ) > 100.
    ls_return-message_v3 = iv_message+100(50).
  ENDIF.
  IF strlen( iv_message ) > 150.
    ls_return-message_v4 = iv_message+150(50).
  ENDIF.

  CALL FUNCTION 'BALW_BAPIRETURN_GET2'
    EXPORTING
      type   = ls_return-type
      cl     = ls_return-id
      number = ls_return-number
      par1   = ls_return-message_v1
      par2   = ls_return-message_v2
      par3   = ls_return-message_v3
      par4   = ls_return-message_v4
    IMPORTING
      return = ls_return.

  APPEND ls_return TO ct_return.

ENDFORM.
