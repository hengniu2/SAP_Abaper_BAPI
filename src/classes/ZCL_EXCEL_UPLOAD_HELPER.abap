CLASS zcl_excel_upload_helper DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_row,
        row_no   TYPE i,
        col_name TYPE string,
        value    TYPE string,
      END OF ty_row,
      ty_row_tab TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_upload_row,
        row_no TYPE i,
        data   TYPE string_table,
      END OF ty_upload_row,
      ty_upload_tab TYPE STANDARD TABLE OF ty_upload_row WITH EMPTY KEY.

    CLASS-METHODS file_open_dialog
      RETURNING
        VALUE(rv_filepath) TYPE string.

    CLASS-METHODS upload_csv
      IMPORTING
        iv_filepath       TYPE string
        iv_separator      TYPE c DEFAULT ';'
        iv_has_header     TYPE abap_bool DEFAULT abap_true
      EXPORTING
        et_header         TYPE string_table
        et_rows           TYPE ty_upload_tab
      RAISING
        cx_static_check.

    CLASS-METHODS get_value
      IMPORTING
        it_header TYPE string_table
        is_row    TYPE ty_upload_row
        iv_column TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

ENDCLASS.

CLASS zcl_excel_upload_helper IMPLEMENTATION.

  METHOD file_open_dialog.
    DATA lt_files TYPE filetable.
    DATA lv_rc    TYPE i.

    cl_gui_frontend_services=>file_open_dialog(
      EXPORTING
        window_title            = 'Select upload file'
        default_extension       = 'csv'
        file_filter             = 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*'
        mult_selection            = abap_false
      CHANGING
        file_table                = lt_files
        rc                        = lv_rc
      EXCEPTIONS
        file_open_dialog_failed   = 1
        cntl_error                = 2
        error_no_gui              = 3
        not_supported_by_gui      = 4
        OTHERS                    = 5 ).

    IF sy-subrc = 0 AND lines( lt_files ) > 0.
      READ TABLE lt_files INDEX 1 INTO rv_filepath.
    ENDIF.
  ENDMETHOD.

  METHOD upload_csv.
    DATA lt_raw       TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    DATA lv_line      TYPE string.
    DATA lv_row_no    TYPE i VALUE 1.
    DATA ls_row       TYPE ty_upload_row.
    DATA lt_cols      TYPE string_table.
    DATA lv_col       TYPE string.
    DATA lv_idx       TYPE i.

    IF iv_filepath IS INITIAL.
      RAISE EXCEPTION TYPE cx_static_check
        EXPORTING
          textid = cx_static_check=>generic_error_message
          previous = NEW cx_root( ).
    ENDIF.

    cl_gui_frontend_services=>gui_upload(
      EXPORTING
        filename = iv_filepath
        filetype = 'ASC'
      CHANGING
        data_tab = lt_raw
      EXCEPTIONS
        file_open_error         = 1
        file_read_error         = 2
        no_batch                = 3
        gui_refuse_filetransfer = 4
        invalid_type            = 5
        no_authority            = 6
        unknown_error           = 7
        bad_data_format         = 8
        header_not_allowed      = 9
        separator_not_allowed   = 10
        header_too_long         = 11
        unknown_dp_error        = 12
        access_denied           = 13
        dp_out_of_memory        = 14
        disk_full               = 15
        dp_timeout              = 16
        not_found               = 17
        OTHERS                  = 18 ).

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_static_check
        EXPORTING
          textid = cx_static_check=>generic_error_message.
    ENDIF.

    CLEAR: et_header, et_rows.

    LOOP AT lt_raw INTO lv_line.
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.

      SPLIT lv_line AT iv_separator INTO TABLE lt_cols.

      IF iv_has_header = abap_true AND lv_row_no = 1.
        et_header = lt_cols.
        lv_row_no = lv_row_no + 1.
        CONTINUE.
      ENDIF.

      CLEAR ls_row.
      ls_row-row_no = lv_row_no.
      ls_row-data   = lt_cols.
      APPEND ls_row TO et_rows.
      lv_row_no = lv_row_no + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_value.
    DATA lv_col_upper TYPE string.
    DATA lv_header    TYPE string.
    DATA lv_idx       TYPE i.

    lv_col_upper = iv_column.
    TRANSLATE lv_col_upper TO UPPER CASE.

    LOOP AT it_header INTO lv_header.
      lv_idx = sy-tabix.
      TRANSLATE lv_header TO UPPER CASE.
      IF lv_header = lv_col_upper.
        READ TABLE is_row-data INDEX lv_idx INTO rv_value.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
