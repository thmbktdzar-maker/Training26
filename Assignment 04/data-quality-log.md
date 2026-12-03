# Customer Data Quality Log

| column | problem | example | how many rows | fix | formula used |
|---|---|---|---:|---|---|
| `zone` | Spelling, abbreviation, and case variants | `N`, `North `, `north`, `Sth`, `south`, `E.`, `east`, `W`, `west` | 239 | Trim whitespace and map every variant to `North`/`South`/`East`/`West` through the lookup tab; `VLOOKUP` is case-insensitive | `lookup!A2:B14` plus `=IFERROR(VLOOKUP(TRIM(raw!F2),lookup!A:B,2,FALSE),"Unknown")` |
| `email` | Missing values | Customer IDs such as `1039`, `1047`, `1066` | 138 | Investigate source or mark as missing; do not fabricate an address | `=COUNTBLANK(raw!D2:D3430)` |
| `email` | Case inconsistency | `BIANCA.SINGH50@GMAIL.COM` | 208 | Normalize to lowercase | `=LOWER(TRIM(D2))` |
| `email` | Surrounding whitespace | Emails with leading/trailing spaces near the bottom of the file | 24 | Remove surrounding whitespace before lowercasing | `=TRIM(D2)` |
| `email` | Clean helper (`email_norm`) | Case, whitespace, and blanks handled together | 3428 kept rows (138 blanks preserved) | One helper column applies the email fixes; blank emails stay blank and are not filled in | `=IF(OR(ISBLANK(raw!D2),TRIM(raw!D2)=""),"",LOWER(TRIM(raw!D2)))` |
| `phone` | Three or more stored formats | `5557911906`, `(555) 807-7613`, `+1 555-381-9396` | 2892 dash; 174 digits; 187 international; 175 parentheses; 1 other (blank test row) | Keep only the last 10 digits | Sheets: `=RIGHT(REGEXREPLACE(raw!E2,"\D",""),10)`; Calc: `=RIGHT(REGEX(raw!E2;"\D";"";"g"),10)`; workbook also includes an `IFERROR` + `SUBSTITUTE` fallback so the xlsx recalculates in Excel |
| `signup_date` | Two date formats | `01/01/2025` and `2025-01-02` | 691 slash; 2738 ISO | Slashed dates are proved MM/DD/YYYY, not DD/MM: **0** slashed rows have first part >12, while **402** have second part >12. Convert ISO and slashed values to one true date type. | `=IF(MID(raw!G2,5,1)="-",DATE(VALUE(LEFT(raw!G2,4)),VALUE(MID(raw!G2,6,2)),VALUE(RIGHT(raw!G2,2))),DATE(VALUE(RIGHT(raw!G2,4)),VALUE(LEFT(raw!G2,2)),VALUE(MID(raw!G2,4,2))))` |
| `customer_id` / all columns | Non-customer test record | `9999,TEST,ACCOUNT,qa@sweetlayers.test,,North,2025-01-02,Internal` | 1 | Remove or quarantine the test record before customer analysis; the `clean` tab excludes it. Only one row matches | Evidence on the `test-account-evidence` tab: name is `TEST ACCOUNT`; email is the reserved `.test` domain (`qa@sweetlayers.test`); phone is blank; channel is the only `Internal` entry. Formula filter: `=FILTER(raw!A2:H3430,(raw!A2:A3430<>9999)*(raw!H2:H3430<>"Internal"))` |
| `acquisition_channel` | Internal/test channel | `Internal` | 1 | Remove with the test account or classify as test-only | `=COUNTIF(raw!H2:H3430,"Internal")` |

## Clean tab

- `clean!A:H` keeps the source columns for the retained rows; `clean!I:L` are the four helper columns built from `raw`: `email_norm`, `phone_norm`, `zone_std`, and `signup_date_std`.
- `signup_date_std` is a real Excel date (number format `yyyy-mm-dd`), not text.
- The internal test account is excluded from `clean`; the proof is on the `test-account-evidence` tab (customer_id `9999`, name `TEST ACCOUNT`, email `qa@sweetlayers.test`, blank phone, channel `Internal`). The only row matching is this one.
- Slashed-date proof: first part >12 = **0**, second part >12 = **402**. If the format were DD/MM/YYYY, the first part would exceed 12 in 402 rows; instead the second part does, so the slashed dates are MM/DD/YYYY.
