CLASS zcl_excel_upload_helper DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      ty_line       TYPE string,
      ty_header_tab TYPE STANDARD TABLE OF ty_line,
      BEGIN OF ty_upload_row,
        row_no TYPE i,
        line   TYPE ty_line,
      END OF ty_upload_row,
      ty_upload_tab TYPE STANDARD TABLE OF ty_upload_row.

    CLASS-METHODS file_open_dialog
      RETURNING
        VALUE(rv_filepath) TYPE string.

    CLASS-METHODS upload_csv
      IMPORTING
        iv_filepath   TYPE string
        iv_separator  TYPE char1 DEFAULT ';'
        iv_has_header TYPE char1 DEFAULT 'X'
      EXPORTING
        et_header     TYPE ty_header_tab
        et_rows       TYPE ty_upload_tab.

    CLASS-METHODS get_value
      IMPORTING
        it_header    TYPE ty_header_tab
        is_row       TYPE ty_upload_row
        iv_column    TYPE string
        iv_separator TYPE char1 DEFAULT ';'
      RETURNING
        VALUE(rv_value) TYPE string.

ENDCLASS.

CLASS zcl_excel_upload_helper IMPLEMENTATION.

  METHOD file_open_dialog.
    DATA lt_files TYPE filetable.
    DATA lv_rc    TYPE i.

    cl_gui_frontend_services=>file_open_dialog(
      EXPORTING
        window_title      = 'Select upload file'
        default_extension = 'csv'
        file_filter       = 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*'
        multiselection    = abap_false
      CHANGING
        file_table        = lt_files
        rc                = lv_rc
      EXCEPTIONS
        OTHERS            = 1 ).

    IF sy-subrc = 0 AND lines( lt_files ) > 0.
      READ TABLE lt_files INDEX 1 INTO rv_filepath.
    ENDIF.
  ENDMETHOD.

  METHOD upload_csv.
    DATA lt_raw    TYPE STANDARD TABLE OF string.
    DATA lv_line   TYPE string.
    DATA lv_row_no TYPE i VALUE 1.
    DATA ls_row    TYPE ty_upload_row.

    IF iv_filepath IS INITIAL.
      RETURN.
    ENDIF.

    cl_gui_frontend_services=>gui_upload(
      EXPORTING
        filename = iv_filepath
        filetype = 'ASC'
      CHANGING
        data_tab = lt_raw
      EXCEPTIONS
        OTHERS   = 1 ).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CLEAR: et_header, et_rows.

    LOOP AT lt_raw INTO lv_line.
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.

      IF iv_has_header = 'X' AND lv_row_no = 1.
        SPLIT lv_line AT iv_separator INTO TABLE et_header.
        lv_row_no = lv_row_no + 1.
        CONTINUE.
      ENDIF.

      CLEAR ls_row.
      ls_row-row_no = lv_row_no.
      ls_row-line   = lv_line.
      APPEND ls_row TO et_rows.
      lv_row_no = lv_row_no + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_value.
    DATA lt_cols      TYPE STANDARD TABLE OF string.
    DATA lv_col_upper TYPE string.
    DATA lv_header    TYPE string.
    DATA lv_idx       TYPE i.

    SPLIT is_row-line AT iv_separator INTO TABLE lt_cols.

    lv_col_upper = iv_column.
    TRANSLATE lv_col_upper TO UPPER CASE.

    LOOP AT it_header INTO lv_header.
      lv_idx = sy-tabix.
      TRANSLATE lv_header TO UPPER CASE.
      IF lv_header = lv_col_upper.
        READ TABLE lt_cols INDEX lv_idx INTO rv_value.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
