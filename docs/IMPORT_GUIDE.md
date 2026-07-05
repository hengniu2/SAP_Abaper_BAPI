# SAP Import Guide

## Step 1 — Create Function Groups

In SE80 or SE37, create these function groups and assign them to your package:

| Function Group | Main Include (paste shared code) |
|----------------|----------------------------------|
| `ZFG_COMMON` | `ZFG_COMMON_BAPI_UTIL` |
| `ZFG_SD` | Include `ZFG_COMMON_BAPI_UTIL` in top include |
| `ZFG_MM` | Include `ZFG_COMMON_BAPI_UTIL` in top include |
| `ZFG_PP` | Include `ZFG_COMMON_BAPI_UTIL` in top include |
| `ZFG_PS` | Include `ZFG_COMMON_BAPI_UTIL` in top include |
| `ZFG_FI` | Include `ZFG_COMMON_BAPI_UTIL` in top include |

## Step 2 — Create Class

Create global class `ZCL_EXCEL_UPLOAD_HELPER` in SE24 and paste source from `src/classes/`.

## Step 3 — Create Function Modules

For each file under `src/function_modules/`, create the FM in the matching function group:

1. SE37 → Function Builder → Create
2. Paste source from the `.abap` file
3. Activate

## Step 4 — Create Test Programs

For each file under `src/programs/`:

1. SE38 → Create report
2. Paste source
3. Create include `ZTEST_BAPI_EXCEL_COMMON` (SE38) and paste from `src/includes/`
4. Activate

## Step 5 — Test

1. Open Excel template from `templates/excel/`
2. Replace placeholder values with valid master data from your SAP system
3. Save as CSV (semicolon-delimited)
4. Run the matching `ZTEST_*_EXCEL` program
5. Select the CSV file and review the ALV log

## Notes

- Field names in CSV headers must match column names expected by each test program (case-insensitive).
- Sample values are placeholders — they will fail until replaced with real customer/material/vendor/etc. numbers.
- Use `IV_TESTRUN = 'X'` in SE37 when validating FM logic without committing.
- Record all objects in one transport request for client delivery.
