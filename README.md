# SSIS Incremental Data Load (Flat File → SQL Server)

## Overview

This project is an **ETL pipeline built with SQL Server Integration Services (SSIS)** that loads data from a flat file (CSV) into a SQL Server table using **incremental loading**.

Instead of deleting and reloading the whole table on every run, the package compares the incoming file with the data already in the database and only processes what is new or changed:

- **New records** (Id not found in the destination) are **inserted**.
- **Changed records** (Id exists but one or more columns have different values) are **updated**.
- **Unchanged records** are **ignored**, so they cost no extra writes.

Every run is recorded in an **audit table** (`dbo.audit_log`) with the package name, target table, number of rows inserted, number of rows updated, and the run date and time.

### Why incremental loading?

- Faster than a full reload when the data is large
- Keeps existing data intact
- Makes every load traceable through the audit log
- Can be re-run safely, because running it twice with the same file doesn't duplicate rows

### Technologies

- SQL Server
- SQL Server Integration Services (SSIS)
- T-SQL
- Visual Studio (SSDT)

## Data Flow

![Data flow](docs/data_flow.png)

## How it works

1. **Execute SQL Task (setup)** – creates `audit_log` and `Emails` if missing, and recreates the staging table `ZZ_Email_Updated`. See [`sql/01_setup.sql`](sql/01_setup.sql).
2. **Data Flow Task**
   - **Flat File Source** reads the input file.
   - **Lookup** matches incoming rows to `dbo.Emails` on `Id`.
     - **No match** → **Row Count** (stores inserted count in a variable) → **OLE DB Destination** (`dbo.Emails`).
     - **Match** → **Conditional Split** (only rows where a column actually changed) → **OLE DB Destination 1** (`dbo.ZZ_Email_Updated`).
3. **Execute SQL Task (update + audit)** – updates `Emails` from the staging table, then writes inserted/updated counts to `audit_log`. See [`sql/02_update_and_audit.sql`](sql/02_update_and_audit.sql).
## Package Execution Results

### 1. First run: all records inserted

On the first run the destination table is empty, so every row goes through the **Lookup No Match Output** and is inserted into `dbo.Emails`.

![First run - all records inserted](docs/run1_all_records_inserted.png)

### 2. Second run: one record changed in the file

After changing one record in the source file and running the package again, only that row goes through the **Lookup Match Output** and the **Conditional Split** (Updated Records). Exactly one record is updated.

![Second run - one record updated](docs/run2_one_record_updated.png)

### Audit log

Each run is recorded in `dbo.audit_log`:

![Audit log](docs/Audit_log.png)

## Tables

| Table | Purpose |
|---|---|
| `dbo.Emails` | Destination table |
| `dbo.ZZ_Email_Updated` | Staging table for changed rows (recreated each run) |
| `dbo.audit_log` | Per-run record of rows inserted / updated |

### All tables

![All tables](docs/All_tables.png)

## Setup

1. Create a SQL Server database and update the OLE DB connection manager.
2. Point the Flat File connection to your file (see [`data/emails_sample.csv`](data/emails_sample.csv)).
3. Create package variable `User::RowCountInserted` (Int32) and map it in the Row Count transformation and as parameter 0 of the final Execute SQL Task.
4. Run the package in Visual Studio (SSDT) or deploy to the SSIS Catalog.

## Requirements

- SQL Server + SQL Server Integration Services
- Visual Studio with SQL Server Data Tools (SSDT)

## Project structure

```
├── ssis/     # SSIS project (.dtsx, .dtproj, .sln)
├── sql/      # T-SQL used in the Execute SQL Tasks
├── data/     # Sample (fake) input data
└── docs/     # Screenshots
```
