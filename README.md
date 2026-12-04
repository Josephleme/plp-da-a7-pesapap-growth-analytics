# PesaPap Growth Analytics Engine

### Project Summary
This warehouse architecture processes user activation pathways, transaction histories, and onboarding experiments for the Kenyan fintech platform **PesaPap**. It includes a full programmatic ETL script, target SQL analysis views, and experimental data modeling.

### Schema Blueprint

#### 1. Table: `users`
*   `user_id` (INTEGER, Primary Key): Unique platform identification token.
*   `signup_date` (TEXT): ISO format registration timestamp.
*   `county` (TEXT): Geographical operations sector in Kenya.
*   `acquisition_channel` (TEXT): Inbound marketing routing channel.

#### 2. Table: `transactions`
*   `txn_id` (INTEGER, Primary Key): Unique transaction ledger sequence item.
*   `user_id` (INTEGER, Foreign Key -> `users.user_id`): Transacting customer link.
*   `txn_date` (TEXT): Transaction timestamp record.
*   `product` (TEXT): Asset vertical (`Airtime`, `Bill Pay`, `Send Money`, `Merchant Pay`).
*   `amount` (REAL): Transaction value local denomination currency (Kes).

#### 3. Table: `experiment`
*   `user_id` (INTEGER, Primary Key -> `users.user_id`): Variant test target.
*   `group` (TEXT): Assigned branch parameter (`A` = Legacy, `B` = Simplified Sign-up).
*   `converted` (INTEGER): Direct activation status flag (`0` = Abandoned, `1` = Converted).

### How to Execute

1. **Environment Initialization:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Generate Raw Infrastructure Data:**
   ```bash
   python generate_data.py
   ```
3. **Execute Analytics Pipeline & Notebook Notebooks:**
   Open a Jupyter notebook context and execute cells inside `pesapap_analysis.ipynb` from top-to-bottom.

### Headline Recommendation
**Approve full deployment of the Group B onboarding variant.** The simplified sign-up screen generated a **+31.96% relative lift** in onboarding completion with verified statistical significance ($p = 0.00517$).
