# SAP BAPI Wrapper Project

Contract deliverable: custom function modules that wrap standard SAP BAPIs, plus test programs that read Excel upload files and post transactions.

## Scope

| # | Module | BAPI | Wrapper FM | Test Program |
|---|--------|------|--------------|--------------|
| 1 | SD | `BAPI_SALESORDER_CREATEFROMDAT2` | `ZFM_SD_SO_CREATE` | `ZTEST_SD_SO_EXCEL` |
| 2 | SD | `BAPI_BILLINGDOC_CREATE` | `ZFM_SD_BILLING_CREATE` | `ZTEST_SD_BILLING_EXCEL` |
| 3 | MM | `BAPI_PO_CREATE1` | `ZFM_MM_PO_CREATE` | `ZTEST_MM_PO_EXCEL` |
| 4 | MM | `BAPI_INCOMINGINVOICE_CREATE` | `ZFM_MM_INVOICE_CREATE` | `ZTEST_MM_INVOICE_EXCEL` |
| 5 | PP | `BAPI_PRODORD_CREATE` | `ZFM_PP_PRODORD_CREATE` | `ZTEST_PP_PRODORD_EXCEL` |
| 6 | PP | `BAPI_PROCORD_CREATE` | `ZFM_PP_PROCORD_CREATE` | `ZTEST_PP_PROCORD_EXCEL` |
| 7 | PP | `BAPI_PRODORDCONF_CREATE_TT` | `ZFM_PP_PRODORDCONF_CREATE` | `ZTEST_PP_PRODORDCONF_EXCEL` |
| 8 | MM | `BAPI_GOODSMVT_CREATE` | `ZFM_MM_GOODSMVT_CREATE` | `ZTEST_MM_GOODSMVT_EXCEL` |
| 9 | PS | `BAPI_NETWORK_CONF_ADD` | `ZFM_PS_NETWORK_CONF_ADD` | `ZTEST_PS_NETWORK_CONF_EXCEL` |
| 10 | FI | `BAPI_ACC_DOCUMENT_POST` | `ZFM_FI_ACC_DOC_POST` | `ZTEST_FI_ACC_DOC_EXCEL` |

## Repository Layout

```
docs/                          Project design and BAPI parameter reference
templates/excel/               Sample Excel upload layouts (CSV for easy editing)
src/
  includes/                    Shared ABAP includes
  function_modules/            One subfolder per wrapper FM
  programs/                    Excel upload test reports
```

## Development Approach

Each wrapper function module:

1. Accepts input parameters matching the underlying BAPI (structures + tables).
2. Calls the standard BAPI inside a logical unit of work.
3. Evaluates the `RETURN` table for errors.
4. Commits via `BAPI_TRANSACTION_COMMIT` on success, rolls back on failure.
5. Returns `EV_SUCCESS`, document number(s), and `ET_RETURN` to the caller.

Each test program:

1. Prompts for an Excel/CSV file path (via `CL_GUI_FRONTEND_SERVICES`).
2. Parses rows into internal tables using `ZCL_EXCEL_UPLOAD_HELPER`.
3. Maps rows to BAPI input structures.
4. Calls the wrapper FM per row (or grouped batch where applicable).
5. Displays an ALV log with row number, status, document number, and messages.

## Transport & Naming

- Custom namespace: `Z*` (adjust to customer namespace if required, e.g. `/ZNS/`).
- Package suggestion: `ZBAPI_WRAPPERS` or customer-provided package.
- All objects should be recorded in a single transport request for delivery.

## Prerequisites (SAP System)

- Appropriate SAP modules licensed and configured (SD, MM, PP, PS, FI).
- Master data available for testing (materials, vendors, customers, plants, etc.).
- User authorization for BAPI execution and document creation.
- Frontend services enabled for file upload on test client.

## Getting Started

1. Read `docs/PROJECT_OVERVIEW.md` for business context.
2. Read `docs/TECHNICAL_DESIGN.md` for implementation standards.
3. Import ABAP sources from `src/` into your SAP system (SE38/SE37 or abapGit/ADT).
4. Activate all objects.
5. Use sample files in `templates/excel/` to run test programs.

## Status

| Object | Status |
|--------|--------|
| Shared utilities | Draft |
| All 10 wrapper FMs | Draft |
| All 10 test programs | Draft |
| Excel templates | Draft |
