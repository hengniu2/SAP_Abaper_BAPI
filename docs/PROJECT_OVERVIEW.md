# Project Overview — BAPI Wrapper Development

## What the Client Is Asking For

The client needs an ABAP developer to build a **reusable integration layer** on top of ten standard SAP BAPIs. External systems (or manual test tools) should not call BAPIs directly; they call **custom function modules** that:

- Provide a stable, project-specific interface.
- Encapsulate commit/rollback logic.
- Standardize error handling and return messages.

Additionally, **test/report programs** must prove each wrapper works by reading data from **Excel upload files** and creating real SAP documents.

## BAPI Breakdown by SAP Module

### SD — Sales & Distribution

#### 1. Sales Order — `BAPI_SALESORDER_CREATEFROMDAT2`

Creates a sales order (transaction VA01 equivalent).

**Typical inputs:** order header (`ORDER_HEADER_IN`), partner tables (`ORDER_PARTNERS`), item tables (`ORDER_ITEMS_IN`, `ORDER_SCHEDULES_IN`, conditions).

**Output:** Sales document number (`SALESDOCUMENT`).

**Business use:** Order intake from external CRM, EDI, or middleware.

#### 2. Billing Document — `BAPI_BILLINGDOC_CREATE`

Creates a billing document (invoice/credit memo — VF01 equivalent).

**Typical inputs:** billing date, reference document (delivery or order), item selection.

**Output:** Billing document number.

**Business use:** Automated invoicing after goods issue or service confirmation.

---

### MM — Materials Management

#### 3. Purchase Order — `BAPI_PO_CREATE1`

Creates a purchase order (ME21N equivalent).

**Typical inputs:** header (`POHEADER`), items (`POITEM`), schedules, account assignment, texts.

**Output:** PO number.

**Business use:** Procure-to-pay integrations, vendor portals.

#### 4. Incoming Invoice — `BAPI_INCOMINGINVOICE_CREATE`

Posts a logistics invoice verification document (MIRO equivalent).

**Typical inputs:** invoice header, PO reference, item amounts, tax.

**Output:** Invoice document number.

**Business use:** Vendor invoice automation.

#### 8. Goods Movement — `BAPI_GOODSMVT_CREATE`

Posts goods receipt, goods issue, transfer, etc. (MIGO equivalent).

**Typical inputs:** movement type, plant, storage location, material, quantity, batch.

**Output:** Material document number.

**Business use:** Warehouse integrations, production confirmations linked to inventory.

---

### PP — Production Planning

#### 5. Production Order — `BAPI_PRODORD_CREATE`

Creates a production order (CO01 equivalent).

**Typical inputs:** material, plant, quantity, basic dates, order type.

**Output:** Production order number.

#### 6. Process Order — `BAPI_PROCORD_CREATE`

Creates a process/manufacturing order for process industries.

**Typical inputs:** material, plant, quantity, resources, phases.

**Output:** Process order number.

#### 7. Shop Floor Confirmation — `BAPI_PRODORDCONF_CREATE_TT`

Confirms production/process order operations (time tickets / confirmations).

**Typical inputs:** order number, operation, yield, scrap, activity quantities, dates.

**Output:** Confirmation number.

**Business use:** MES / shop floor system integration.

---

### PS — Project Systems

#### 9. Network Confirmation — `BAPI_NETWORK_CONF_ADD`

Confirms activities in a project network (CN25/CJ20N related).

**Typical inputs:** network, activity, confirmation quantities, dates, personnel.

**Output:** Confirmation data.

**Business use:** Project progress reporting from external project tools.

---

### FI — Financial Accounting

#### 10. Accounting Document — `BAPI_ACC_DOCUMENT_POST`

Posts a financial accounting document (FB01 equivalent).

**Typical inputs:** document header, GL line items (`ACCOUNTGL`), customer/vendor lines, tax.

**Output:** Company code, fiscal year, document number.

**Business use:** General ledger integrations, manual journal automation.

---

## Deliverable Checklist

- [ ] 10 function modules in SE37, fully documented
- [ ] 10 test programs with file upload and result log
- [ ] Sample Excel/CSV templates per transaction type
- [ ] Transport request with all objects
- [ ] Brief test evidence (screenshots or log exports) per BAPI

## Risks & Dependencies

| Risk | Mitigation |
|------|------------|
| Missing master data | Document required master data per test case |
| Authorization failures | Provide required auth objects list |
| BAPI extension fields (BAdI/enhancements) | Confirm if customer uses custom BAPI extensions |
| Excel format differences | Use CSV templates with fixed column headers |
| Commit behavior | Wrappers commit by default; add `IV_NO_COMMIT` flag if caller batches |

## Recommended Implementation Order

1. **FI Accounting Document** — simplest to test in isolation
2. **MM PO + Goods Movement** — common integration path
3. **SD Sales Order + Billing** — depends on SD master data
4. **PP orders + confirmation** — needs routing/BOM/material master
5. **PS network confirmation** — needs project structure in place
