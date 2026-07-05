*&---------------------------------------------------------------------*
*& Include          ZTEST_BAPI_EXCEL_COMMON
*& Shared types and forms for Excel upload test programs
*&---------------------------------------------------------------------*

TYPES:
  BEGIN OF ty_log,
    row_no     TYPE i,
    status     TYPE c LENGTH 1,
    doc_number TYPE string,
    message    TYPE string,
  END OF ty_log,
  ty_log_tab TYPE STANDARD TABLE OF ty_log WITH EMPTY KEY.

DATA: gt_log    TYPE ty_log_tab,
      gt_header TYPE string_table,
      gt_rows   TYPE zcl_excel_upload_helper=>ty_upload_tab.

FORM append_log
  USING    iv_row_no     TYPE i
           iv_status     TYPE c
           iv_doc_number TYPE string
           iv_message    TYPE string.

  DATA ls_log TYPE ty_log.

  ls_log-row_no     = iv_row_no.
  ls_log-status     = iv_status.
  ls_log-doc_number = iv_doc_number.
  ls_log-message    = iv_message.
  APPEND ls_log TO gt_log.

ENDFORM.

FORM append_log_from_return
  USING    iv_row_no     TYPE i
           iv_status     TYPE c
           iv_doc_number TYPE string
           it_return     TYPE bapiret2_t.

  DATA ls_return TYPE bapiret2.
  DATA lv_msg    TYPE string.

  READ TABLE it_return WITH KEY type = 'E' INTO ls_return.
  IF sy-subrc <> 0.
    READ TABLE it_return WITH KEY type = 'S' INTO ls_return.
  ENDIF.
  IF sy-subrc <> 0 AND lines( it_return ) > 0.
    READ TABLE it_return INDEX 1 INTO ls_return.
  ENDIF.

  lv_msg = ls_return-message.
  IF lv_msg IS INITIAL.
    CONCATENATE ls_return-type ls_return-id ls_return-number INTO lv_msg SEPARATED BY space.
  ENDIF.

  PERFORM append_log USING iv_row_no iv_status iv_doc_number lv_msg.

ENDFORM.

FORM upload_file.

  DATA lv_path TYPE string.

  lv_path = zcl_excel_upload_helper=>file_open_dialog( ).
  IF lv_path IS INITIAL.
    MESSAGE 'No file selected' TYPE 'S' DISPLAY LIKE 'E'.
    STOP.
  ENDIF.

  TRY.
      zcl_excel_upload_helper=>upload_csv(
        EXPORTING
          iv_filepath = lv_path
        IMPORTING
          et_header   = gt_header
          et_rows     = gt_rows ).
    CATCH cx_static_check.
      MESSAGE 'File upload failed' TYPE 'S' DISPLAY LIKE 'E'.
      STOP.
  ENDTRY.

  IF gt_rows IS INITIAL.
    MESSAGE 'No data rows found in upload file' TYPE 'S' DISPLAY LIKE 'W'.
    STOP.
  ENDIF.

ENDFORM.

FORM display_log_alv.

  DATA lo_alv TYPE REF TO cl_salv_table.

  IF gt_log IS INITIAL.
    MESSAGE 'No log entries to display' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = lo_alv
        CHANGING
          t_table      = gt_log ).
    CATCH cx_salv.
      RETURN.
  ENDTRY.

  lo_alv->display( ).

ENDFORM.
