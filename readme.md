# MRM-Standard User Portal & SQL Optimization Lab (v2)

A hands-on exploration and learning project that evolves a basic ColdFusion biodata portal **[v1 Dayabumi](https://github.com/Kuasawan-Murbawan/DayaBumi/releases/tag/v1.0-CFTrainingDB)** into an enterprise-style full-CRUD web application backed by **Stored Procedures**, **MRM naming conventions**, and **SQL query performance tuning**.


---

## 1. Tech Stack

| Layer | Technologies & Patterns Used |
| :--- | :--- |
| **Backend** | ColdFusion (CFML), CFC Service Layer, lifecycle & route guards |
| **Database** | Microsoft SQL Server, SQL Stored Procedures, Views/Joins, Clustered & Non-Clustered Indexes |
| **Frontend** | HTML5, Bootstrap 4.6 (cards, alerts, badges, navbars), JavaScript / jQuery |
| **Security & Flow** | cfstoredproc, cfprocparam, cfqueryparam, SHA-256 password hashing + case-sensitive, `sessionRotate()`, `encodeForHTMLAttribute()`, Post/Redirect/Get (PRG), Bitwise Flag Masking (`bitOr()` / `bitAnd()`) |
| **Performance & Diagnostics** | SSMS Estimated & Actual Execution Plans (`Ctrl + L`, `Ctrl + M`), |
| **Version Control** | Git & GitHub feature-branch workflow with Pull Requests |

---

## 2. Overview for Each Page & Core Component

### Application & Service Layer
* **`Application.cfc`** — Manages application and session lifecycles (`this.sessionManagement`, `this.datasource`). Initializes the shared `APPLICATION.contactPrefs` bitwise lookup array (`1` = Email, `2` = SMS/WhatsApp, `4` = Phone Call, `8` = Push Notification) in `onApplicationStart()`, sets default `SESSION.isLoggedIn` and `SESSION.userID` values in `onSessionStart()`, and acts as a route guard in `onRequestStart()` to redirect unauthenticated users away from protected pages to `login.cfm`.
* **`components/UserService.cfc`** — Centralizes database interaction so `.cfm` pages stay focused on UI and request handling. Wraps `<cfstoredproc>` calls (`sspUSRDataInsert`, `sspUSRDataSelect`, `sspUSRDataUpdate`, `sspUSRDataDelete`, `sspUSRHobbySync`, `sspUSRDataLogin`), decodes bitwise contact masks (`getContactPreference`), and keeps simple lookup queries (`USR_PROF`, `USR_HOBBY`) clean.

### Public & Authentication Pages
* **`register.cfm`** — Dynamic registration form populated from `USR_PROF` (profession dropdown), `USR_HOBBY` (hobby checkboxes), and `APPLICATION.contactPrefs` (bitwise checkboxes). Includes salary (`mnEXPECTEDSAL`) and experience (`nEXPYEARS`) inputs, password confirmation, flash error alerts, and client-side JS for Malaysian IC validation, age calculation, and automatic gender selection.
* **`register_action.cfm`** — Server-side POST handler for registration. Blocks direct `GET` requests, validates inputs, hashes the password, packs contact preferences with `bitOr()`, delegates user creation and optional hobby syncing to `UserService.cfc`, and redirects via PRG.
* **`login.cfm`** — Bootstrap login card that renders and immediately clears (`structDelete()`) one-time flash alerts (`SESSION.successMsg` and `SESSION.errorMsg`) and posts credentials to `login_action.cfm`.
* **`login_action.cfm`** — Authenticates the user via `sspUSRDataLogin`, checks that the account is active (`btACTIVE = 1`), compares lowercase SHA-256 hashes with `compare()`, rotates the session ID (`sessionRotate()`), initializes authenticated `SESSION` keys, and redirects to `landing.cfm`.
* **`logout.cfm`** — Resets and clears `SESSION` data (`structClear(SESSION)`) and redirects back to `login.cfm`.

### Protected User Pages
* **`landing.cfm`** — Authenticated profile dashboard. Fetches both user biodata (joined with `USR_PROF`) and mapped hobbies (`USR_HOBBYMAP` joined with `USR_HOBBY`) in a **single database round-trip** using dual result sets from `sspUSRDataSelect`. Unpacks `bCONTACTMASK` into Bootstrap badges with `bitAnd()` (plus binary verification via `formatBaseN()`), escapes all output with `encodeForHTML()`, and links to profile editing, account deactivation, and logout.
* **`edit_profile.cfm`** — Pre-populated profile editor for the logged-in user. Formats `dtDOB` for HTML `<input type="date">`, pre-checks existing hobbies using `valueList()` + `listFind()`, pre-checks contact preferences with `bitAnd()`, and submits edits to `edit_profile_action.cfm`.
* **`edit_profile_action.cfm`** — Validates updated profile fields (without requiring password re-entry), rebuilds `contactMask`, executes `sspUSRDataUpdate` and `sspUSRHobbySync` via `UserService.cfc`, and redirects to `landing.cfm` with a success flash alert.
* **Account Deactivation / Delete Handler** — Calls `sspUSRDataDelete` to soft-delete the active user (`@abt_harddel = 0`, setting `btACTIVE = 0` and recording `'D'` in `USR_AUDITLOG`), verifies the affected row count (`val(result) LTE 0` for errors/no-ops), clears `SESSION`, and redirects to `login.cfm`.
* **`directory.cfm`** *(search & filtering exploration)* — Paired with `sspUSRDataSearch` to explore filtering users by name, profession (`iPROFID`), and active status (`btACTIVE`), serving as the real-world target for Phase 4 index tuning.

---

## 3. Flow: Registration -> Login -> Landing (With Validation)

Every state-changing form follows the **Post/Redirect/Get (PRG)** pattern so browser refreshes never re-submit `POST` requests and action URLs stay hidden behind clean display routes.

```text
[register.cfm] --POST--> [register_action.cfm] --302--> [login.cfm]
                               |                             |
                           (error)                         POST
                               v                             v
                         [register.cfm]              [login_action.cfm]
                                                             |
                                                 +-----------+-----------+
                                              (fail)                 (pass)
                                                 v                       v
                                            [login.cfm]        [Application.cfc Guard]
                                                                         |
                                                                         v
                                                                   [landing.cfm]
```

### Step 1: Registration (`register.cfm` -> `register_action.cfm`)
1. **Client-Side Validation (`register.cfm`):**
   * Enforces a 12-digit Malaysian IC (`YYMMDDXXXXXX`) matching the selected Date of Birth.
   * Automatically calculates age and derives gender from the IC's final digit (odd = `'M'`, even = `'F'`).
   * Syncs the derived gender to a hidden input (`#gender-hidden`) because browsers omit `disabled` radio buttons from the `FORM` payload.
2. **Server-Side Validation (`register_action.cfm`):**
   * Rejects direct `GET` requests or empty `FORM` scopes.
   * Applies `<cfparam>` defaults for optional checkbox fields (`FORM.hobby`, `FORM.contactpreference`) so unticked boxes never throw undefined-variable errors.
   * Verifies required fields are non-empty, `isDate(FORM.dob)` is valid, `FORM.profession` is a positive numeric ID, and `compare(FORM.password, FORM.confirmpassword) EQ 0`.
   * Computes `lCase(hash(trim(FORM.password), "SHA-256"))` and packs selected contact channels into a single integer via `bitOr()`.
3. **Database Execution & Validation (`UserService.cfc` -> SQL Server):**
   * `sspUSRDataInsert` checks `USR_DATA` for a duplicate `vaEMAIL` and returns `@ai_result = -1` if already registered (redirecting back with `SESSION.errorMsg`).
   * On success (`@ai_result = 1`), inserts the user, captures `SCOPE_IDENTITY()` into `@ai_newuserid`, and automatically writes an `'I'` record to `USR_AUDITLOG`.
   * If hobbies were selected, `sspUSRHobbySync` verifies the user exists (`-1`) and pre-validates all hobby IDs against `USR_HOBBY` (`-2`) before inserting into `USR_HOBBYMAP` (skipping duplicates safely).
   * Sets `SESSION.successMsg` and redirects via `<cflocation url="login.cfm" addtoken="false">`.

### Step 2: Login (`login.cfm` -> `login_action.cfm`)
1. **Flash Display (`login.cfm`):** Renders `SESSION.successMsg` or `SESSION.errorMsg` escaped with `encodeForHTML()`, then removes the key with `structDelete()` so it only appears once.
2. **Credential & Status Verification (`login_action.cfm`):**
   * Blocks direct `GET` access and empty email/password submissions.
   * Calls `sspUSRDataLogin` to fetch minimal auth fields (`iUSERID`, `vaNAME`, `vaEMAIL`, `vaPASSWDHASH`, `btACTIVE`).
   * Confirms `recordCount EQ 1`, ensures `btACTIVE EQ 1` (preventing soft-deleted accounts from logging in), and checks the lowercase SHA-256 hash using **case-sensitive** `compare()`.
3. **Session Hardening:**
   * Calls `sessionRotate()` to defeat session fixation attacks.
   * Sets `SESSION.isLoggedIn = true`, `SESSION.userID`, and `SESSION.userName`, then redirects to `landing.cfm`.

### Step 3: Protected Dashboard (`Application.cfc` -> `landing.cfm`)
1. **Route Guard (`Application.cfc`):** `onRequestStart()` inspects the target page and redirects unauthenticated visitors (`NOT SESSION.isLoggedIn`) to `login.cfm` with a flash error before the page executes.
2. **Dual Result-Set Load (`landing.cfm`):** Calls `UserService.getFullBiodata(SESSION.userID)` -> `sspUSRDataSelect`, receiving:
   * **Result Set 1 (`qUser`):** User profile `LEFT JOIN USR_PROF` (so profiles still load even if profession is missing).
   * **Result Set 2 (`qHobbies`):** User hobbies `INNER JOIN USR_HOBBYMAP` & `USR_HOBBY`.
3. **Safe Rendering:** Unpacks `bCONTACTMASK` with `bitAnd()` into badges and wraps every database field in `encodeForHTML()` to neutralize stored XSS payloads.

---

## 4. Difference vs. v1 Dayabumi

The original **v1 Dayabumi** build (`CFTrainingDB`) proved out basic registration, login, bitwise masking, and PRG routing using inline CFML queries. **v2** refactors the entire data layer to match MRM enterprise SQL standards and full-CRUD workflows.

| Dimension | v1 — Dayabumi (`CFTrainingDB`) | v2 — MRM-Standard Portal (`MRMTrainDB`) |
| :--- | :--- | :--- |
| **Table & Column Naming** | Generic names (`biodata`, `profession`, `hobbies`, `UserHobbies`) and legacy `TEXT`/`VARCHAR` columns | Strict `ABC_NAME` tables (`USR_DATA`, `USR_PROF`, `USR_HOBBY`, `USR_HOBBYMAP`, `USR_AUDITLOG`) and typed prefixes (`i`, `si`, `va`, `a`, `dt`, `b`, `mn`, `n`, `bt`) using `NVARCHAR` |
| **SQL Execution Model** | Inline `<cfquery>` statements directly in action templates and small CFCs | Dedicated T-SQL Stored Procedures (`sspUSRDataInsert`, `sspUSRDataSelect`, `sspUSRDataUpdate`, `sspUSRDataDelete`, `sspUSRDataLogin`, `sspUSRDataSearch`, `sspUSRHobbySync`) invoked via `<cfstoredproc>` in `UserService.cfc` |
| **Read Round-Trips** | Separate `<cfquery>` calls on `landing.cfm` for biodata, profession, and hobbies | Single `<cfstoredproc>` call to `sspUSRDataSelect` returning **two result sets** (`resultset="1"` and `resultset="2"`) |
| **CRUD & Deletion** | Create + Read only; no profile editing or account deletion | Full CRUD including `edit_profile.cfm`, **Soft Delete** (`btACTIVE = 0`), optional transactional Hard Delete (`@abt_harddel = 1`), and lookup active flags (`USR_PROF.btACTIVE`) |
| **Auditability** | Application-level `<cflog>` entries only | Database-level `USR_AUDITLOG` table automatically written inside CRUD stored procedures (`'I'`, `'U'`, `'D'`) |
| **Concurrency & T-SQL Hygiene** | Standard ad-hoc queries | `SET NOCOUNT ON`, `WITH (NOLOCK)` on reads, `@a*` (argument) vs. `@l*` (local) parameter prefixes, explicit `OUTPUT` status codes (`1`, `0`, `-1`, `-2`), and `BEGIN TRAN` / `ROLLBACK TRAN` error handling |
| **Performance Testing** | Small 10-row dev dataset | 100,000-row synthetic load-testing lab in SSMS + version-controlled index migration (`003_add_optimization_indexes.sql`) |

---

## 5. What I've Learned

### SQL Transactions, Stored Procedures & T-SQL Discipline
* **Transaction Safety (`BEGIN TRAN`, `COMMIT`, `ROLLBACK`):** Multi-table mutations (such as hard-deleting from `USR_HOBBYMAP` then `USR_DATA` while writing `'D'` to `USR_AUDITLOG`) belong inside `BEGIN TRY ... BEGIN TRAN ... COMMIT TRAN` with `IF @@TRANCOUNT > 0 ROLLBACK TRAN` in `CATCH`. Learned that `@@TRANCOUNT` measures open transaction nesting depth—not affected rows—while `@@ROWCOUNT` tracks how many rows an `UPDATE` or `DELETE` actually touched.
* **All-or-Nothing Validation & Temp Tables:** Inside `sspUSRHobbySync`, validating the user and checking every parsed hobby ID from `STRING_SPLIT` against `USR_HOBBY` *before* looping prevents partial inserts. Guarding cleanup with `IF OBJECT_ID('tempdb..#TempItems') IS NOT NULL DROP TABLE #TempItems` avoids `Msg 3701` compile/runtime errors on early returns.
* **T-SQL Gotchas & Conventions:** Single quotes (`N'...'`) define string literals while double quotes (`"..."`) are treated as column identifiers (`Msg 207`). Using `SET NOCOUNT ON` prevents extra row-count packets from interfering with drivers, and `WITH (NOLOCK)` prevents routine reads from blocking under load.
* **Pragmatic `<cfstoredproc>` vs. `<cfquery>`:** Stored procedures shine for writes, audit logging, multi-result-set reads, and shared business rules; plain `<cfquery>` (always with `<cfqueryparam>`) remains simpler and cleaner for basic single-table dropdown lookups.

### SQL Performance Tuning & Execution Plans (Phase 4 Lab)
* **Why Dev Queries Timeout in Production:** A query that looks instant on 10 rows can trigger `CFQUERY TIMEOUT` at 100,000+ rows. Populating 100,000 synthetic users with a set-based tally CTE made real bottlenecks immediately visible.
* **Reading SSMS Execution Plans:** Plans flow **right-to-left** (data access on the right, final output on the left), and arrow thickness shows row volume. Single-query batch percentages (`100%`) are relative to that batch only—real performance is judged by **operators** and **`Logical Reads`** (8 KB pages read) from `SET STATISTICS IO, TIME ON;`, since wall-clock elapsed time can fluctuate on cold reads even when CPU time drops to `0 ms`.
* **Clustered Index Scan vs. Index Seek:** Filtering on an unindexed column (`vaNAME`) forces a **Clustered Index Scan** across every page, whereas filtering on the clustered PK (`iUSERID`) performs a direct B-tree **Clustered Index Seek** in ~3 logical reads.
* **Non-Clustered Indexes, Covering Indexes & Key Lookups:**
  * A non-clustered index is **not** a new table—it is a separate sorted B-tree lookup structure automatically maintained by SQL Server, and it automatically includes the clustered key (`iUSERID`) as its row locator.
  * Foreign Keys (like `iPROFID`) are **not** automatically indexed in SQL Server. Creating `IX_USR_DATA_iPROFID_btACTIVE ON dbo.USR_DATA (iPROFID, btACTIVE) INCLUDE (vaNAME, vaEMAIL)` turned a full table scan into a fast **Index Seek**.
  * Requesting columns outside the index (such as `vaABOUTME` or `SELECT *`) forces a **Key Lookup** back to `PK_USR_DATA` for every matched row—so selecting only needed columns matters.
* **Index Trade-Offs (Don't Over-Index):** Including every column duplicates the table, wastes buffer pool memory, and slows down `INSERT`, `UPDATE`, and `DELETE`. Indexes are an investment—only worth keeping when a query pattern is frequent and the table is large enough to benefit.
* **SARGability & Wildcards:** Wrapping an indexed column in a function (`WHERE LEFT(vaEMAIL, 12) = ...`) or using a leading wildcard (`WHERE vaNAME LIKE N'%User%'`) prevents B-tree seeks and forces a scan. Prefix patterns (`LIKE N'trainee99000%'`) stay SARGable, and when substring searches are truly required, pairing them with selective filters or `TOP` limits keeps them safe.

### ColdFusion, Security & Architecture Patterns
* **Defensive Web Security:** Parameterized inputs (`<cfqueryparam>` / `<cfprocparam>`) defeat SQL injection, `encodeForHTML()` / `encodeForHTMLAttribute()` stop XSS, `sessionRotate()` mitigates session fixation, and `compare()` avoids ColdFusion's case-insensitive `EQ` pitfall when verifying hashes.
* **HTML Form & UI Edge Cases:** Disabled radio buttons are excluded from `FORM` submissions (solved via a synced hidden input or preventing clicks without disabling); separating `edit_profile_action.cfm` cleanly from `register_action.cfm` avoids carrying over registration-only validation like password confirmation.
* **Bitwise Masking & Architecture Concepts:** Bitwise flags (`bitOr()` / `bitAnd()`) cleanly store multi-select preferences in a single integer column. Also explored MRM's **Fusebox** (`folder`) vs. **Fuseaction** (`action/file`) routing pattern, `<cfinclude>` vs. `<cfmodule>` scope behavior, and structured Git branching (`feat/`, `fix/`, `perf/`).
