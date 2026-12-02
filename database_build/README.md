# Database Build

The database was built in MySQL using DBeaver. It contains 19 tables connected by primary and foreign keys. The completed database can be restored directly from the SQL dump or built manually using the database schema, cleaned datasets and scripts.

## 1. Files and folders

| File or folder | Description |
| --- | --- |
| `clean_datasets/` | Contains the cleaned CSV files used for database construction. Also includes supplementary_csv.R, which generates additional CSV files through data integration and transformation. |
| `create_database.sql` | SQL script exported from DrawDB to create the 19 tables, including fields, primary keys and foreign keys. |
| `csv_extraction.sql` | Extracts the required columns from the source CSV files and removes duplicate records where necessary. Run this script using the CSV Basic connection in DBeaver. |
| `parameter_group_membership.sql` | Rebuilds the parameter group membership using the classification rules and removes parameters that describe experimental settings rather than phenotypes. Run this script in MySQL after importing the parameters and parameter groups. |
| `dump-impc_mouse_knockout_phenotyping.sql` | SQL dump containing the completed database structure and data. Use this file to restore the database directly. |

## 2. Restore the completed database

Create a MySQL connection in DBeaver. Create an empty database named `impc_mouse_knockout_phenotyping` if the dump does not create it automatically.

Restore `dump-impc_mouse_knockout_phenotyping.sql` using DBeaver's Restore Database function and refresh the Database Navigator after the restore. Check that all 19 tables are present.

The dump already contains the imported data and parameter group membership. Do not run the other construction scripts again when using this method.

## 3. Build the database manually

### Create the database structure

Create an empty MySQL database named `impc_mouse_knockout_phenotyping`. Select this database and execute `create_database.sql` in the MySQL SQL editor to create the tables and relationships.

### Database connection and data import

Create a new connection in DBeaver using the CSV Basic driver. Select the folder `clean_datasets`, which contains the CSV files prepared for the database.

Once the connection is established, the CSV files appear as tables in the Database Navigator. This allows the source files to be queried directly without changing them.

For the `procedures` table, use `parameters_sql.csv` as the source. Since several parameters belong to the same procedure, the procedure information is repeated in this file. Use the SQL command `SELECT DISTINCT` to remove duplicates.

```sql
SELECT DISTINCT
    procedure_id,
    procedure_name,
    procedure_description
FROM parameters_sql;
```

The original file contained 5,311 rows, and the query returned 51 unique procedure records.

Export the query results directly to the MySQL database using DBeaver's Data Transfer function. Select the existing `procedures` table and map each of the three source columns to the corresponding target column. Keep the existing table structure. The same method was used for the other queries in `csv_extraction.sql`.

### Prepare the remaining data

Run the R script `supplementary_csv.R` with the cleaned source CSV files in the working directory. Install the `tidyr` and `dplyr` packages if required. The script merges gene information, extracts additional parameters, converts tissue expression data from wide to long format, separates multiple mouse genotype IDs and prepares the homology data.

Import the extracted data and the additional CSV files into their corresponding MySQL tables. Import the parent tables before the tables that reference them. Keep the foreign key constraints enabled.

| Import order | Tables | Source or method |
| --- | --- | --- |
| 1 | `procedures`, `genes`, `diseases` | CSV extraction and `Genes.csv` |
| 2 | `parameter` | Parameter extraction followed by `extra_parameters.csv` |
| 3 | `parameter_versions`, `alleles`, `human_genes` | CSV extraction |
| 4 | `analyses` | Select the corresponding fields from `cleaned_data.csv` |
| 5 | `source_files`, `tissue_expression`, `gene_disease` | CSV extraction and `Tissue_expression.csv` |
| 6 | `disease_models` | `Disease_models.csv` |
| 7 | `species`, `mouse_ensembl_genes` | Species records and `Mouse_ensembl_genes.csv` |
| 8 | `homology_genes`, `mouse_gene_mapping` | `Homology_genes.csv` and `Mouse_gene_mapping.csv` |
| 9 | `homology_type` | `Homology_type.csv` |
| 10 | `parameter_groups`, `parameter_group_membership` | Group records and `parameter_group_membership.sql` |

For `parameter`, convert the original TRUE/FALSE values to 1/0 before storing them as BOOLEAN. Import the additional parameter IDs and names, leaving unavailable procedure IDs, descriptions and mandatory status as NULL. A total of 1,043 additional parameters were added.

Convert missing values to SQL NULL where appropriate during data transfer, especially for nullable foreign keys and numeric fields. Preserve the original p-values.

The eight `parameter_groups` records and three `species` records were inserted separately. Use the corresponding records in the completed dump to reproduce their IDs and metadata. The species IDs must be 1 for human, 2 for gibbon and 3 for zebrafish to match the R script. The group IDs must match the IDs used in `parameter_group_membership.sql`.

### Parameter group classification

After importing all parameters and the eight parameter groups, run `parameter_group_membership.sql` in the MySQL connection. The script clears and rebuilds the membership table, applies the additional rules for other pipelines and removes experimental setup parameters from the relevant groups.

Check the results before committing the transaction. The final classification contained 2,159 membership records. The existing `inclusion_criteria` descriptions were retained; the latest classification and exclusion rules are recorded in the SQL script.

## 4. Database validation

Check the table row counts after importing the data. Some of the main validation results were:

| Table | Record count |
| --- | ---: |
| `procedures` | 51 |
| `parameter` | 4,643 |
| `parameter_groups` | 8 |
| `parameter_group_membership` | 2,174 |
| `analyses` | 27,313 |
| `species` | 3 |

Check that 1,043 parameters have a NULL `procedure_id`. These parameters came from other pipelines for which procedure metadata was not available in the supplied parameter file.

The manual build involves both SQL and R scripts and data transfer in DBeaver. The SQL dump is the complete version of the constructed database and is the recommended method for restoring it.

