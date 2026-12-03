# Customer Data Quality Log

| column | problem | example | how many rows | fix | formula used |
|---|---|---|---:|---|---|
| `zone` | Spelling and abbreviation variants | `N`, `NORTH `, `Sth`, `E.`, `W` | 135 | Trim whitespace and map `N`/`North `/`North` → `North`; `Sth`/`South` → `South`; `E.`/`East` → `East`; `W`/`West` → `West` | `lookup!A:B` plus `=IFERROR(VLOOKUP(TRIM(raw!F2),lookup!A:B,2,FALSE),"Unknown")` |
| `email` | Missing values | Customer IDs such as `1039`, `1047`, `1066` | 138 | Investigate source or mark as missing; do not fabricate an address | `=COUNTBLANK(raw!D2:D3430)` |
| `email` | Case inconsistency | `BIANCA.SINGH50@GMAIL.COM` | 208 | Normalize to lowercase | `=LOWER(TRIM(D2))` |
| `email` | Surrounding whitespace | Emails with leading/trailing spaces near the bottom of the file | 24 | Remove surrounding whitespace before lowercasing | `=TRIM(D2)` |
| `phone` | Three or more stored formats | `5557911906`, `(555) 807-7613`, `+1 555-381-9396` | 2892 dash; 174 digits; 187 international; 175 parentheses; 1 other | Keep only the last 10 digits | `=RIGHT(REGEXREPLACE(raw!E2,"\D",""),10)` |
| `signup_date` | Two date formats | `01/01/2025` and `2025-01-02` | 691 slash; 2738 ISO | Slashed dates proved MM/DD/YYYY: 0 slashed rows have first part >12; 402 have second part >12. Convert ISO and slashed values to one true date type. | `=IF(LEFT(raw!G2,4)="20",DATE(VALUE(LEFT(raw!G2,4)),VALUE(MID(raw!G2,6,2)),VALUE(RIGHT(raw!G2,2))),DATE(VALUE(RIGHT(raw!G2,4)),VALUE(LEFT(raw!G2,2)),VALUE(MID(raw!G2,4,2))))` |
| `customer_id` / all columns | Non-customer test record | `9999,TEST,ACCOUNT,qa@sweetlayers.test,,North,2025-01-02,Internal` | 1 | Remove or quarantine the test record before customer analysis; the `clean` tab excludes it | Evidence: names are `TEST ACCOUNT`; email is a reserved-looking `qa@sweetlayers.test`; phone is blank; channel is `Internal`. Formula filter: `=FILTER(raw!A2:H3430,(raw!A2:A3430<>9999)*(raw!H2:H3430<>"Internal"))` |
| `acquisition_channel` | Internal/test channel | `Internal` | 1 | Remove with the test account or classify as test-only | `=COUNTIF(raw!H2:H3430,"Internal")` |
