# SQL-ready CSV generation (22 tables)

| Output CSV | Required columns (in order) | Source file(s) | How to generate |
|---|---|---|---|
| `Genes.csv` | `gene_accession_id`, `gene_symbol` | `cleaned_data.csv`; `human_genes.csv` | Combine experimental `gene_accession_id`/`gene_symbol` with disease-reference `MGI_mouse_id`/`mouse_symbol` (rename to the target columns). Keep one row per MGI ID; review conflicting symbols. |
| `Alleles.csv` | `allele_symbol`, `gene_accession_id` | `cleaned_data.csv` | Select both columns; remove missing allele symbols and duplicate allele–gene pairs. |
| `Strains.csv` | `strain_id`, `strain_name` | `cleaned_data.csv` | Get distinct, non-missing `strain_name` values and assign stable integer IDs. |
| `Life_stages.csv` | `life_stage_id`, `mouse_life_stage` | `cleaned_data.csv` | Get distinct, non-missing life stages and assign stable integer IDs. |
| `Tissues.csv` | `tissue_id`, `tissue_name` | `cleaned_data.csv` | Take the 11 `lacz_` column names, remove the `lacz_` prefix and assign integer IDs. |
| `Analyses.csv` | `analysis_id`, `gene_accession_id`, `allele_symbol`, `strain_id`, `life_stage_id`, `parameterId`, `p_value` | `cleaned_data.csv`; generated `Strains.csv` and `Life_stages.csv` | Select analysis fields; replace strain and life-stage labels with their lookup IDs; rename `parameter_stable_id` to `parameterId`. |
| `Source_files.csv` | `analysis_id`, `source_file` | `cleaned_data.csv` | Select `analysis_id` and rename `file` to `source_file`; keep the original filename. |
| `Tissue_expression.csv` | `analysis_id`, `tissue_id`, `expression_value` | `cleaned_data.csv`; generated `Tissues.csv` | Pivot the 11 `lacz_` columns from wide to long; map each tissue to `tissue_id`, preserving original expression labels and missing values. |
| `Procedures.csv` | `procedure_id`, `name`, `description` | `procedures.csv` | Select the three columns. |
| `Parameter.csv` | `parameterId`, `name`, `description`, `procedure_id`, `is_mandatory` | `clean_parameter_2.csv`; `cleaned_data.csv` | Rename `isMandatory` to `is_mandatory` and encode as 1/0/NULL. Add parameter IDs observed only in `cleaned_data.csv`, using `parameter_name` where available; leave unknown metadata NULL. |
| `Parameter_versions.csv` | `impcParameterOrigId`, `parameterId` | `parameter_versions_clean.csv` | Select the two ID columns; retain source original IDs. |
| `Parameter_groups.csv` | `group_id`, `group_name` | Coursework requirements and Group 8 choices | Create six rows: 1 Weight; 2 Images; 3 Brain; 4 Immune; 5 Cardiovascular; 6 Bone. |
| `Parameter_group_membership.csv` | `parameterId`, `group_id` | Generated `Parameter.csv` and `Parameter_groups.csv`; parameter descriptions/procedures | Propose groups based on names, descriptions and test similarity; review assignments; export distinct, valid parameter–group pairs. |
| `Human_genes.csv` | `hgnc_id`, `human_symbol`, `human_name`, `MGI_mouse_id` | `human_genes.csv` | Select these four columns; omit `mouse_symbol` from this output (it is used when building `Genes.csv`). |
| `Diseases.csv` | `do_id`, `do_name` | `diseases.csv` | Select both columns. |
| `Gene_disease.csv` | `hgnc_id`, `do_id` | `gene_disease.csv` | Select both columns and retain unique gene–disease pairs. |
| `Disease_models.csv` | `hgnc_id`, `do_id`, `mouse_genotype_id` | `disease_models.csv` | Select three columns and retain unique combinations. |
| `Species.csv` | `species_id`, `species_name`, `scientific_name` | `species.csv` | Select the three columns, retaining the supplied IDs. |
| `Mouse_ensembl_genes.csv` | `mouse_ensembl_id`, `mouse_gene_name` | `mouse_ensembl_genes_clean.csv`; `MGIBatchReport_20261120_105909.xlsx` | Start with the cleaned Ensembl gene list; add IDs found only in the MGI workbook, using available names and keeping one row per Ensembl ID. |
| `Homology_genes.csv` | `homolog_ensembl_id`, `homolog_name`, `species_id` | `homolog_genes_clean.csv` | Select these three columns. |
| `Homology_type.csv` | `mouse_ensembl_id`, `homolog_ensembl_id`, `last_common_ancestor`, `homology_type`, `percent_identity` | `homology_clean.csv` | Select these five columns; retain unique mouse–homolog ID pairs. |
| `Mouse_gene_mapping.csv` | `MGI_mouse_id`, `mouse_ensembl_id` | `MGIBatchReport_20261120_105909.xlsx` | Extract `MGI Gene/Marker ID` (column C) and `Ensembl ID` (column G); rename them, remove blank/invalid pairs and deduplicate by the two-column combination, not by MGI ID alone. |
