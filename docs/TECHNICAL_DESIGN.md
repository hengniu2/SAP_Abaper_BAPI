# Technical Design

## Architecture

```
Excel/CSV File
      │
      ▼
Test Program (ZTEST_*_EXCEL)
      │  parse rows → internal table
      │  map to BAPI structures
      ▼
Wrapper FM (ZFM_*)
      │  CALL FUNCTION standard BAPI
      │  check RETURN table
      │  COMMIT or ROLLBACK
      ▼
Standard SAP BAPI
      │
      ▼
SAP Document Created
```

## Naming Standards

| Object Type | Pattern | Example |
|-------------|---------|---------|
| Function Module | `ZFM_<module>_<short_desc>` | `ZFM_SD_SO_CREATE` |
| Function Group | `ZFG_<module>` | `ZFG_SD` |
| Test Program | `ZTEST_<module>_<short_desc>_EXCEL` | `ZTEST_SD_SO_EXCEL` |
| Include | `Z<FG>_<purpose>` | `ZFG_COMMON_BAPI_UTIL` |
| Local Class | `ZCL_<description>` | `ZCL_EXCEL_UPLOAD_HELPER` |

## Wrapper FM Standard Interface

Every wrapper includes at minimum:

| Parameter | Direction | Description |
|-----------|-----------|-------------|
| `IV_TESTRUN` | IMPORT | Optional — maps to BAPI `TESTRUN` where supported |
| `IV_NO_COMMIT` | IMPORT | Skip commit (for batch callers) |
| `EV_SUCCESS` | EXPORT | `X` if you can treat as success |
| `ET_RETURN` | TABLES | BAPIRET2 messages |
| BAPI-specific imports | IMPORT/TABLES | Pass-through to underlying BAPI |

Document number exports vary by BAPI (e.g. `EV_SALESDOCUMENT`, `EV_MAT_DOC`).

## Shared Error Handling

Include program `ZFG_COMMON_BAPI_UTIL` provides:

- `z_check_bapi_return` — scans `BAPIRET2` for type `E` or `A`
- `z_bapi_commit` — `BAPI_TRANSACTION_COMMIT` with wait
- `z_bapi_rollback` — `BAPI_TRANSACTION_ROLLBACK`

```abap
" Pattern inside each wrapper after BAPI call:
lv_success = z_check_bapi_return( et_return ).
IF lv_success = abap_true AND iv_no_commit IS INITIAL.
  z_bapi_commit( ).
ELSEIF lv_success = abap_false.
  z_bapi_rollback( ).
ENDIF.
ev_success = lv_success.
```

## Excel Upload Approach

Test programs use class `ZCL_EXCEL_UPLOAD_HELPER`:

1. `file_open_dialog` — F4 help for file selection
2. `upload_csv` — reads tab-delimited or semicolon CSV (export from Excel)
3. `get_value` — case-insensitive column lookup per row

**Why CSV instead of native XLSX in ABAP:** CSV avoids dependency on specific Excel OLE/ABAP2XLSX libraries and is easy for the client to edit. Excel files can be saved as "CSV UTF-8" using the provided templates.

## Test Program Standard Flow

```abap
START-OF-SELECTION.
  perform upload_file.
  perform process_rows.
  perform display_log.

FORM process_rows.
  LOOP AT lt_rows INTO ls_row.
    " Map columns → BAPI structures
    CALL FUNCTION 'ZFM_...'
      ...
    APPEND result to log table.
  ENDLOOP.
ENDFORM.
```

Log ALV columns: `ROW`, `STATUS`, `DOC_NUMBER`, `MESSAGE`.

## Authorization Objects (Typical)

| BAPI Area | Auth Objects |
|-----------|--------------|
| SD | `V_VBAK_VKO`, `V_VBRK_VKO`, billing type |
| MM | `M_BEST_EKO`, `M_BEST_EKG`, `M_MATE_WRK` |
| PP | `C_AFKO_AT1`, confirmation auth |
| PS | `C_PROJ_TCD`, network confirmation |
| FI | `F_BKPF_BUK`, posting keys |

Confirm exact objects with the customer's basis team.

## Transport Contents

One transport request should contain:

- Function groups: `ZFG_COMMON`, `ZFG_SD`, `ZFG_MM`, `ZFG_PP`, `ZFG_PS`, `ZFG_FI`
- All `ZFM_*` function modules
- All `ZTEST_*` programs
- Class `ZCL_EXCEL_UPLOAD_HELPER`
- (Optional) MESSAGE class `ZBC_BAPI` for custom messages

## Testing Strategy

1. Unit test each FM in SE37 with minimal valid data (refer to SAP BAPI documentation).
2. Run Excel test program with one row — verify document in SAP (VA03, ME23N, FB03, etc.).
3. Run multi-row file — verify log and error handling for bad rows.
4. Test rollback: intentional error on row 2 should not commit row 1 if processed in single session (depends on design — current design commits per successful row).

## Per-Row vs Batch Commit

**Current design:** Each row is an independent LUW (commit per successful row). Failed rows do not affect prior successful rows.

If the client requires all-or-nothing batch processing, set `IV_NO_COMMIT = 'X'` on all calls except the last and add batch commit logic in the test program.
