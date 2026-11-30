-- Gene, Allele, Strain

-- Query target genes
SELECT *
FROM genes
WHERE mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
);

-- Query alleles and strains
SELECT DISTINCT
    g.mouse_symbol,
    g.gene_accession_id,
    a.allele_symbol,
    a.strain_name
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol;

-- Count analysis records for each gene
SELECT
    g.mouse_symbol,
    COUNT(a.analysis_id) AS analysis_count
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol;

-- Parameter and Parameter Groups

-- Query parameters and parameter groups
SELECT DISTINCT
    g.mouse_symbol,
    p.parameterId,
    p.parameter_name,
    pg.group_name
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
LEFT JOIN parameter_group_membership pgm
    ON p.parameterId = pgm.parameterId
LEFT JOIN parameter_groups pg
    ON pgm.group_id = pg.group_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, pg.group_name, p.parameterId;

-- Count parameters in each group for each gene
SELECT
    g.mouse_symbol,
    COALESCE(pg.group_name, 'Ungrouped') AS parameter_group,
    COUNT(DISTINCT p.parameterId) AS parameter_count
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
LEFT JOIN parameter_group_membership pgm
    ON p.parameterId = pgm.parameterId
LEFT JOIN parameter_groups pg
    ON pgm.group_id = pg.group_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol, pg.group_name
ORDER BY g.mouse_symbol, pg.group_name;

--	p-value and Significant Phenotypes

-- Query p-values for each gene
SELECT
    g.mouse_symbol,
    a.analysis_id,
    a.allele_symbol,
    p.parameterId,
    p.parameter_name,
    a.p_value
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
LEFT JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, a.p_value IS NULL, a.p_value;

-- Query significant phenotypes
SELECT
    g.mouse_symbol,
    a.analysis_id,
    a.allele_symbol,
    p.parameterId,
    p.parameter_name,
    a.p_value
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
LEFT JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
AND a.p_value < 0.05
ORDER BY g.mouse_symbol, a.p_value;

-- Count significant results for each gene
SELECT
    g.mouse_symbol,
    COUNT(a.analysis_id) AS total_analyses,
    COUNT(a.p_value) AS valid_p_values,
    SUM(CASE WHEN a.p_value < 0.05
        THEN 1 ELSE 0 END) AS significant_count
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol;

-- Procedures

-- Query procedures for each gene
SELECT DISTINCT
    g.mouse_symbol,
    p.parameterId,
    p.parameter_name,
    pr.procedure_id,
    pr.procedure_name
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
LEFT JOIN procedures pr
    ON p.procedure_id = pr.procedure_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, pr.procedure_id, p.parameterId;

-- Count parameters in each procedure for each gene
SELECT
    g.mouse_symbol,
    pr.procedure_id,
    COALESCE(pr.procedure_name, 'Unknown') AS procedure_name,
    COUNT(DISTINCT p.parameterId) AS parameter_count
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN parameter p
    ON a.parameter_stable_id = p.parameterId
LEFT JOIN procedures pr
    ON p.procedure_id = pr.procedure_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY
    g.mouse_symbol,
    pr.procedure_id,
    pr.procedure_name
ORDER BY g.mouse_symbol, pr.procedure_id;

-- Disease Associations

-- Query disease associations for each gene
SELECT DISTINCT
    g.mouse_symbol,
    g.gene_accession_id,
    h.hgnc_id,
    h.human_symbol,
    h.human_name,
    d.do_id,
    d.do_name
FROM genes g
LEFT JOIN human_genes h
    ON g.gene_accession_id = h.MGI_mouse_id
LEFT JOIN gene_disease gd
    ON h.hgnc_id = gd.hgnc_id
LEFT JOIN diseases d
    ON gd.do_id = d.do_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, d.do_id;

-- Count associated diseases for each gene
SELECT
    g.mouse_symbol,
    COUNT(DISTINCT d.do_id) AS disease_count
FROM genes g
LEFT JOIN human_genes h
    ON g.gene_accession_id = h.MGI_mouse_id
LEFT JOIN gene_disease gd
    ON h.hgnc_id = gd.hgnc_id
LEFT JOIN diseases d
    ON gd.do_id = d.do_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol
ORDER BY g.mouse_symbol;

-- Disease Models

-- Query disease models for each gene
SELECT DISTINCT
    g.mouse_symbol,
    h.human_symbol,
    h.hgnc_id,
    d.do_id,
    d.do_name,
    dm.mouse_genotype_id
FROM genes g
LEFT JOIN human_genes h
    ON g.gene_accession_id = h.MGI_mouse_id
LEFT JOIN gene_disease gd
    ON h.hgnc_id = gd.hgnc_id
LEFT JOIN diseases d
    ON gd.do_id = d.do_id
LEFT JOIN disease_models dm
    ON gd.hgnc_id = dm.hgnc_id
    AND gd.do_id = dm.do_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, d.do_id, dm.mouse_genotype_id;

-- Count disease models for each gene and disease
SELECT
    g.mouse_symbol,
    d.do_id,
    d.do_name,
    COUNT(DISTINCT dm.mouse_genotype_id) AS model_count
FROM genes g
LEFT JOIN human_genes h
    ON g.gene_accession_id = h.MGI_mouse_id
LEFT JOIN gene_disease gd
    ON h.hgnc_id = gd.hgnc_id
LEFT JOIN diseases d
    ON gd.do_id = d.do_id
LEFT JOIN disease_models dm
    ON gd.hgnc_id = dm.hgnc_id
    AND gd.do_id = dm.do_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol, d.do_id, d.do_name
ORDER BY g.mouse_symbol, d.do_id;

-- Homology

-- Query homologous genes for each gene
SELECT
    g.mouse_symbol,
    g.gene_accession_id,
    m.mouse_ensembl_id,
    s.species_name,
    hg.homolog_ensembl_id,
    hg.homolog_name,
    ht.homology_type,
    ht.last_common_ancestor,
    ht.percent_identity
FROM genes g
LEFT JOIN mouse_gene_mapping m
    ON g.gene_accession_id = m.MGI_mouse_id
LEFT JOIN homology_type ht
    ON m.mouse_ensembl_id = ht.mouse_ensembl_id
LEFT JOIN homology_genes hg
    ON ht.homolog_ensembl_id = hg.homolog_ensembl_id
LEFT JOIN species s
    ON hg.species_id = s.species_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, s.species_name, ht.percent_identity DESC;

-- Count homologous genes by species
SELECT
    g.mouse_symbol,
    s.species_name,
    COUNT(DISTINCT hg.homolog_ensembl_id) AS homolog_count
FROM genes g
LEFT JOIN mouse_gene_mapping m
    ON g.gene_accession_id = m.MGI_mouse_id
LEFT JOIN homology_type ht
    ON m.mouse_ensembl_id = ht.mouse_ensembl_id
LEFT JOIN homology_genes hg
    ON ht.homolog_ensembl_id = hg.homolog_ensembl_id
LEFT JOIN species s
    ON hg.species_id = s.species_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY g.mouse_symbol, s.species_name
ORDER BY g.mouse_symbol, s.species_name;

-- Tissue Expression

-- Query tissue expression for each gene
SELECT
    g.mouse_symbol,
    a.analysis_id,
    a.allele_symbol,
    t.tissue_name,
    t.expression_value
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN tissue_expression t
    ON a.analysis_id = t.analysis_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, a.analysis_id, t.tissue_name;

-- Summarise tissue expression for each gene
SELECT
    g.mouse_symbol,
    t.tissue_name,
    t.expression_value,
    COUNT(*) AS record_count
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN tissue_expression t
    ON a.analysis_id = t.analysis_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
GROUP BY
    g.mouse_symbol,
    t.tissue_name,
    t.expression_value
ORDER BY g.mouse_symbol, t.tissue_name;

-- Source Files

-- Query source files for each gene
SELECT
    g.mouse_symbol,
    a.analysis_id,
    sf.files
FROM genes g
JOIN analyses a
    ON g.gene_accession_id = a.gene_accession_id
JOIN source_files sf
    ON a.analysis_id = sf.analysis_id
WHERE g.mouse_symbol IN (
    'Prkab2', 'Twf1', 'Junb', 'Gjc1', 'Grin3b'
)
ORDER BY g.mouse_symbol, a.analysis_id;