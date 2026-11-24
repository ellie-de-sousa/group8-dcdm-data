
-- 1. Experimental data: reference tables first, then analyses

CREATE TABLE IF NOT EXISTS `Genes` (
  `gene_accession_id` VARCHAR(50) NOT NULL,
  `gene_symbol` VARCHAR(50),
  PRIMARY KEY (`gene_accession_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Alleles` (
  `allele_symbol` VARCHAR(100) NOT NULL,
  `gene_accession_id` VARCHAR(50),
  PRIMARY KEY (`allele_symbol`),
  CONSTRAINT `fk_allele_gene` FOREIGN KEY (`gene_accession_id`)
    REFERENCES `Genes` (`gene_accession_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Strains` (
  `strain_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
  `strain_name` VARCHAR(100),
  PRIMARY KEY (`strain_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Life_stages` (
  `life_stage_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
  `mouse_life_stage` VARCHAR(50),
  PRIMARY KEY (`life_stage_id`)
) ENGINE=InnoDB;


-- 2. Phenotype parameters / procedures / groups

CREATE TABLE IF NOT EXISTS `Procedures` (
  `procedure_id` VARCHAR(20) NOT NULL,
  `name` VARCHAR(255),
  `description` TEXT,
  PRIMARY KEY (`procedure_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Parameter` (
  `parameterId` VARCHAR(50) NOT NULL,
  `name` VARCHAR(255),
  `description` TEXT,
  `procedure_id` VARCHAR(20),
  `is_mandatory` BOOLEAN,
  PRIMARY KEY (`parameterId`),
  CONSTRAINT `fk_parameter_procedure` FOREIGN KEY (`procedure_id`)
    REFERENCES `Procedures` (`procedure_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Parameter_versions` (
  -- These IDs already exist in the source CSV, so do NOT auto-generate them.
  `impcParameterOrigId` INTEGER UNSIGNED NOT NULL,
  `parameterId` VARCHAR(50),
  PRIMARY KEY (`impcParameterOrigId`),
  CONSTRAINT `fk_param_versions_parameter` FOREIGN KEY (`parameterId`)
    REFERENCES `Parameter` (`parameterId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Parameter_groups` (
  `group_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
  `group_name` VARCHAR(50),
  PRIMARY KEY (`group_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Parameter_group_membership` (
  `parameterId` VARCHAR(50) NOT NULL,
  `group_id` INTEGER UNSIGNED NOT NULL,
  PRIMARY KEY (`parameterId`, `group_id`),
  CONSTRAINT `fk_membership_parameter` FOREIGN KEY (`parameterId`)
    REFERENCES `Parameter` (`parameterId`),
  CONSTRAINT `fk_membership_group` FOREIGN KEY (`group_id`)
    REFERENCES `Parameter_groups` (`group_id`)
) ENGINE=InnoDB;


-- 3. Analyses and optional related observation / provenance data

CREATE TABLE IF NOT EXISTS `Analyses` (
  `analysis_id` VARCHAR(50) NOT NULL,
  `gene_accession_id` VARCHAR(50),
  `allele_symbol` VARCHAR(100),
  `strain_id` INTEGER UNSIGNED,
  `life_stage_id` INTEGER UNSIGNED,
  `parameterId` VARCHAR(50),
  `p_value` DOUBLE,
  PRIMARY KEY (`analysis_id`),
  CONSTRAINT `fk_analyses_gene` FOREIGN KEY (`gene_accession_id`)
    REFERENCES `Genes` (`gene_accession_id`),
  CONSTRAINT `fk_analyses_allele` FOREIGN KEY (`allele_symbol`)
    REFERENCES `Alleles` (`allele_symbol`),
  CONSTRAINT `fk_analyses_strain` FOREIGN KEY (`strain_id`)
    REFERENCES `Strains` (`strain_id`),
  CONSTRAINT `fk_analyses_stage` FOREIGN KEY (`life_stage_id`)
    REFERENCES `Life_stages` (`life_stage_id`),
  CONSTRAINT `fk_analyses_parameter` FOREIGN KEY (`parameterId`)
    REFERENCES `Parameter` (`parameterId`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Tissues` (
  `tissue_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
  `tissue_name` VARCHAR(100),
  PRIMARY KEY (`tissue_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Tissue_expression` (
  `analysis_id` VARCHAR(50) NOT NULL,
  `tissue_id` INTEGER UNSIGNED NOT NULL,
  `expression_value` VARCHAR(50),
  PRIMARY KEY (`analysis_id`, `tissue_id`),
  CONSTRAINT `fk_expression_analysis` FOREIGN KEY (`analysis_id`)
    REFERENCES `Analyses` (`analysis_id`),
  CONSTRAINT `fk_expression_tissue` FOREIGN KEY (`tissue_id`)
    REFERENCES `Tissues` (`tissue_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Source_files` (
  `analysis_id` VARCHAR(50) NOT NULL,
  `source_file` VARCHAR(255),
  PRIMARY KEY (`analysis_id`),
  CONSTRAINT `fk_source_analysis` FOREIGN KEY (`analysis_id`)
    REFERENCES `Analyses` (`analysis_id`)
) ENGINE=InnoDB;


-- 4. Human disease information

CREATE TABLE IF NOT EXISTS `Diseases` (
  `do_id` VARCHAR(50) NOT NULL,
  `do_name` VARCHAR(255),
  PRIMARY KEY (`do_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Human_genes` (
  `hgnc_id` VARCHAR(50) NOT NULL,
  `human_symbol` VARCHAR(50),
  `human_name` VARCHAR(255),
  `MGI_mouse_id` VARCHAR(50),
  PRIMARY KEY (`hgnc_id`),
  CONSTRAINT `fk_human_mouse_gene` FOREIGN KEY (`MGI_mouse_id`)
    REFERENCES `Genes` (`gene_accession_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Gene_disease` (
  `hgnc_id` VARCHAR(50) NOT NULL,
  `do_id` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`hgnc_id`, `do_id`),
  CONSTRAINT `fk_gene_disease_human` FOREIGN KEY (`hgnc_id`)
    REFERENCES `Human_genes` (`hgnc_id`),
  CONSTRAINT `fk_gene_disease_disease` FOREIGN KEY (`do_id`)
    REFERENCES `Diseases` (`do_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Disease_models` (
  `hgnc_id` VARCHAR(50) NOT NULL,
  `do_id` VARCHAR(50) NOT NULL,
  `mouse_genotype_id` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`hgnc_id`, `do_id`, `mouse_genotype_id`),
  CONSTRAINT `fk_disease_models_assoc` FOREIGN KEY (`hgnc_id`, `do_id`)
    REFERENCES `Gene_disease` (`hgnc_id`, `do_id`)
) ENGINE=InnoDB;


-- 5. Homology and gene ID mapping

CREATE TABLE IF NOT EXISTS `Species` (
  `species_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
  `species_name` VARCHAR(20),
  `scientific_name` VARCHAR(255),
  PRIMARY KEY (`species_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Mouse_ensembl_genes` (
  `mouse_ensembl_id` VARCHAR(50) NOT NULL,
  `mouse_gene_name` VARCHAR(50),
  PRIMARY KEY (`mouse_ensembl_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Homology_genes` (
  `homolog_ensembl_id` VARCHAR(50) NOT NULL,
  `homolog_name` VARCHAR(50),
  `species_id` INTEGER UNSIGNED,
  PRIMARY KEY (`homolog_ensembl_id`),
  CONSTRAINT `fk_homolog_species` FOREIGN KEY (`species_id`)
    REFERENCES `Species` (`species_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Homology_type` (
  `mouse_ensembl_id` VARCHAR(50) NOT NULL,
  `homolog_ensembl_id` VARCHAR(50) NOT NULL,
  `last_common_ancestor` VARCHAR(50),
  `homology_type` VARCHAR(50),
  `percent_identity` DOUBLE,
  PRIMARY KEY (`mouse_ensembl_id`, `homolog_ensembl_id`),
  CONSTRAINT `fk_homology_mouse` FOREIGN KEY (`mouse_ensembl_id`)
    REFERENCES `Mouse_ensembl_genes` (`mouse_ensembl_id`),
  CONSTRAINT `fk_homology_homolog` FOREIGN KEY (`homolog_ensembl_id`)
    REFERENCES `Homology_genes` (`homolog_ensembl_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `Mouse_gene_mapping` (
  `MGI_mouse_id` VARCHAR(50) NOT NULL,
  `mouse_ensembl_id` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`MGI_mouse_id`, `mouse_ensembl_id`),
  CONSTRAINT `fk_mapping_mgi` FOREIGN KEY (`MGI_mouse_id`)
    REFERENCES `Genes` (`gene_accession_id`),
  CONSTRAINT `fk_mapping_ensembl` FOREIGN KEY (`mouse_ensembl_id`)
    REFERENCES `Mouse_ensembl_genes` (`mouse_ensembl_id`)
) ENGINE=InnoDB;