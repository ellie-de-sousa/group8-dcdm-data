-- Run these queries using the CSV Basic connection in DBeaver.

-- Procedures
SELECT DISTINCT
    procedure_id,
    procedure_name,
    procedure_description
FROM parameters_sql;

-- Parameter
SELECT DISTINCT
    parameterId,
    parameter_name,
    parameter_description,
    procedure_id,
    isMandatory
FROM parameters_sql;

-- Parameter_versions
SELECT
    impcParameterOrigId,
    parameterId
FROM parameter_versions_clean;

-- Alleles
SELECT DISTINCT
    allele_symbol,
    gene_accession_id
FROM cleaned_data
WHERE allele_symbol <> 'NA';

-- Source_files
SELECT
    analysis_id,
    file AS files
FROM cleaned_data;

-- Diseases
SELECT DISTINCT
    do_id,
    do_name
FROM disease_sql;

-- Human_genes
SELECT DISTINCT
    hgnc_id,
    human_symbol,
    human_name,
    MGI_mouse_id
FROM disease_sql;

-- Gene_disease
SELECT
    hgnc_id,
    do_id
FROM disease_sql;