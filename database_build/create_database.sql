CREATE TABLE IF NOT EXISTS `Parameter` (
	`parameterId` VARCHAR(50) NOT NULL,
	`parameter_name` VARCHAR(255),
	`parameter_description` TEXT(65535),
	`procedure_id` VARCHAR(20),
	`isMandatory` BOOLEAN,
	PRIMARY KEY(`parameterId`)
);


CREATE TABLE IF NOT EXISTS `Procedures` (
	`procedure_id` VARCHAR(20) NOT NULL,
	`procedure_name` VARCHAR(255),
	`procedure_description` TEXT(65535),
	PRIMARY KEY(`procedure_id`)
);


CREATE TABLE IF NOT EXISTS `Parameter_versions` (
	`impcParameterOrigId` INTEGER UNSIGNED NOT NULL,
	`parameterId` VARCHAR(50),
	PRIMARY KEY(`impcParameterOrigId`)
);


CREATE TABLE IF NOT EXISTS `Parameter_groups` (
	`group_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`group_name` VARCHAR(50),
	`inclusion_criteria` VARCHAR(255),
	PRIMARY KEY(`group_id`)
);


CREATE TABLE IF NOT EXISTS `Parameter_group_membership` (
	`parameterId` VARCHAR(50) NOT NULL,
	`group_id` INTEGER UNSIGNED NOT NULL,
	PRIMARY KEY(`parameterId`, `group_id`)
);


CREATE TABLE IF NOT EXISTS `Diseases` (
	`do_id` VARCHAR(50) NOT NULL,
	`do_name` VARCHAR(255),
	PRIMARY KEY(`do_id`)
);


CREATE TABLE IF NOT EXISTS `Human_genes` (
	`hgnc_id` VARCHAR(50) NOT NULL,
	`human_symbol` VARCHAR(50),
	`human_name` VARCHAR(255),
	`MGI_mouse_id` VARCHAR(50),
	PRIMARY KEY(`hgnc_id`)
);


CREATE TABLE IF NOT EXISTS `Gene_disease` (
	`hgnc_id` VARCHAR(50) NOT NULL,
	`do_id` VARCHAR(50) NOT NULL,
	PRIMARY KEY(`hgnc_id`, `do_id`)
);


CREATE TABLE IF NOT EXISTS `Disease_models` (
	`hgnc_id` VARCHAR(50) NOT NULL,
	`do_id` VARCHAR(50) NOT NULL,
	`mouse_genotype_id` VARCHAR(50) NOT NULL,
	PRIMARY KEY(`hgnc_id`, `do_id`, `mouse_genotype_id`)
);


CREATE TABLE IF NOT EXISTS `Species` (
	`species_id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`species_name` VARCHAR(20),
	`scientific_name` VARCHAR(255),
	PRIMARY KEY(`species_id`)
);


CREATE TABLE IF NOT EXISTS `Mouse_ensembl_genes` (
	`mouse_ensembl_id` VARCHAR(50) NOT NULL,
	`mouse_gene_name` VARCHAR(50),
	PRIMARY KEY(`mouse_ensembl_id`)
);


CREATE TABLE IF NOT EXISTS `Homology_genes` (
	`homolog_ensembl_id` VARCHAR(50) NOT NULL,
	`homolog_name` VARCHAR(50),
	`species_id` INTEGER UNSIGNED,
	PRIMARY KEY(`homolog_ensembl_id`)
);


CREATE TABLE IF NOT EXISTS `Homology_type` (
	`mouse_ensembl_id` VARCHAR(50) NOT NULL,
	`homolog_ensembl_id` VARCHAR(50) NOT NULL,
	`last_common_ancestor` VARCHAR(50),
	`homology_type` VARCHAR(50),
	`percent_identity` DOUBLE,
	PRIMARY KEY(`mouse_ensembl_id`, `homolog_ensembl_id`)
);


CREATE TABLE IF NOT EXISTS `Analyses` (
	`analysis_id` VARCHAR(50) NOT NULL,
	`gene_accession_id` VARCHAR(50),
	`allele_symbol` VARCHAR(100),
	`strain_name` VARCHAR(100),
	`mouse_life_stage` VARCHAR(100),
	`parameter_stable_id` VARCHAR(50),
	`p_value` DOUBLE,
	PRIMARY KEY(`analysis_id`)
);


CREATE TABLE IF NOT EXISTS `Genes` (
	`gene_accession_id` VARCHAR(50) NOT NULL,
	`mouse_symbol` VARCHAR(50),
	PRIMARY KEY(`gene_accession_id`)
);


CREATE TABLE IF NOT EXISTS `Alleles` (
	`allele_symbol` VARCHAR(100) NOT NULL,
	`gene_accession_id` VARCHAR(50),
	PRIMARY KEY(`allele_symbol`)
);


CREATE TABLE IF NOT EXISTS `Tissue_expression` (
	`analysis_id` VARCHAR(50) NOT NULL,
	`tissue_name` VARCHAR(50) NOT NULL,
	`expression_value` VARCHAR(50),
	PRIMARY KEY(`analysis_id`, `tissue_name`)
);


CREATE TABLE IF NOT EXISTS `Source_files` (
	`analysis_id` VARCHAR(50) NOT NULL,
	`files` VARCHAR(255),
	PRIMARY KEY(`analysis_id`)
);


CREATE TABLE IF NOT EXISTS `Mouse_gene_mapping` (
	`MGI_mouse_id` VARCHAR(50) NOT NULL,
	`mouse_ensembl_id` VARCHAR(50) NOT NULL,
	PRIMARY KEY(`MGI_mouse_id`, `mouse_ensembl_id`)
);


ALTER TABLE `Alleles`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `Genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Parameter`
ADD FOREIGN KEY(`procedure_id`) REFERENCES `Procedures`(`procedure_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Gene_disease`
ADD FOREIGN KEY(`hgnc_id`) REFERENCES `Human_genes`(`hgnc_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Gene_disease`
ADD FOREIGN KEY(`do_id`) REFERENCES `Diseases`(`do_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Disease_models`
ADD FOREIGN KEY(`hgnc_id`, `do_id`) REFERENCES `Gene_disease`(`hgnc_id`, `do_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Homology_type`
ADD FOREIGN KEY(`mouse_ensembl_id`) REFERENCES `Mouse_ensembl_genes`(`mouse_ensembl_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Homology_genes`
ADD FOREIGN KEY(`species_id`) REFERENCES `Species`(`species_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Analyses`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `Genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Analyses`
ADD FOREIGN KEY(`allele_symbol`) REFERENCES `Alleles`(`allele_symbol`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Analyses`
ADD FOREIGN KEY(`parameter_stable_id`) REFERENCES `Parameter`(`parameterId`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Tissue_expression`
ADD FOREIGN KEY(`analysis_id`) REFERENCES `Analyses`(`analysis_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Human_genes`
ADD FOREIGN KEY(`MGI_mouse_id`) REFERENCES `Genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Mouse_gene_mapping`
ADD FOREIGN KEY(`MGI_mouse_id`) REFERENCES `Genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Parameter_versions`
ADD FOREIGN KEY(`parameterId`) REFERENCES `Parameter`(`parameterId`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Parameter_group_membership`
ADD FOREIGN KEY(`parameterId`) REFERENCES `Parameter`(`parameterId`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Parameter_group_membership`
ADD FOREIGN KEY(`group_id`) REFERENCES `Parameter_groups`(`group_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Source_files`
ADD FOREIGN KEY(`analysis_id`) REFERENCES `Analyses`(`analysis_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Mouse_gene_mapping`
ADD FOREIGN KEY(`mouse_ensembl_id`) REFERENCES `Mouse_ensembl_genes`(`mouse_ensembl_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `Homology_type`
ADD FOREIGN KEY(`homolog_ensembl_id`) REFERENCES `Homology_genes`(`homolog_ensembl_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;