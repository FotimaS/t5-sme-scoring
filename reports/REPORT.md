# T5 SME kredit skoringi

## Baseline

- Jamoa nomi
- Model `taxdebt_leverage`
- Run ID
- Coverage
- Gini
- AUC
- Rating monotonic
- Rating max share

## Target auditi

- Train kreditlari va noyob arizalar soni
- Oylik tarixi yo‘q kreditlar soni
- 12 oylik chegaraga yetgan kreditlar
- `report_month` ustunining ma’nosi va tasdiqlangan label qoidasi

## Feature manbalari va mavjudlik vaqti

| Manba | Ariza sanasida mavjudlik qoidasi | Tekshiruv |
|---|---|---|
| `raw.financial_statements` | `submitted_date < app_date` | |
| `raw.tax_monthly` | Hisobotning qachon mavjud bo‘lishi aniqlanadi | |
| `raw.bank_account_monthly` | Oylik ma’lumotning qachon mavjud bo‘lishi aniqlanadi | |
| `raw.court_cases` | Ish ochilgan sana va natija ma’lum bo‘lgan sana alohida tekshiriladi | |
| `raw.owners` | Eganing ariza sanasidagi bog‘lanishi tekshiriladi | |