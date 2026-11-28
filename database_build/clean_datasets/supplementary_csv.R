library(tidyr)
library(dplyr)

# Merge mouse genes from experimental and disease data

experimental <- read.csv("cleaned_data.csv")
disease <- read.csv("disease_sql.csv")

genes_exp <- experimental[, c("gene_accession_id", "gene_symbol")]
genes_dis <- disease[, c("MGI_mouse_id", "mouse_symbol")]

colnames(genes_exp) <- c("gene_accession_id", "mouse_symbol")
colnames(genes_dis) <- c("gene_accession_id", "mouse_symbol")

genes <- rbind(genes_exp, genes_dis)
genes <- unique(genes)
genes <- genes[order(is.na(genes$mouse_symbol)), ]
genes <- genes[!duplicated(genes$gene_accession_id), ]

nrow(genes)
anyDuplicated(genes$gene_accession_id)
sum(is.na(genes$mouse_symbol))

write.csv(genes, "Genes.csv", row.names = FALSE)


# Extract missing parameters from the experimental data

experimental <- read.csv("cleaned_data.csv")
parameters <- read.csv("parameters_sql.csv")
extra_parameters <- unique(
  experimental[, c("parameter_stable_id", "parameter_name")]
)
extra_parameters <- extra_parameters[
  !is.na(extra_parameters$parameter_stable_id) &
    !extra_parameters$parameter_stable_id %in% parameters$parameterId,
]
colnames(extra_parameters)[1] <- "parameterId"
nrow(extra_parameters)
anyDuplicated(extra_parameters$parameterId)
write.csv(extra_parameters,
          "extra_parameters.csv",
          row.names = FALSE)


# Wide-to-Long Transformation

experimental <- read.csv("cleaned_data.csv",
                         na.strings = "NA")

tissue_expression <- experimental %>%
  select(analysis_id, starts_with("lacz_")) %>%
  pivot_longer(
    cols = starts_with("lacz_"),
    names_to = "tissue_name",
    values_to = "expression_value",
    names_prefix = "lacz_"
  )

head(tissue_expression)
nrow(tissue_expression)
anyDuplicated(
  tissue_expression[, c("analysis_id", "tissue_name")]
)
table(tissue_expression$expression_value, useNA = "always")

write.csv(tissue_expression,
          "Tissue_expression.csv",
          row.names = FALSE,
          na = "")



# Split multiple genotype IDs into separate rows

disease <- read.csv("disease_sql.csv",
                    na.strings = "NA")

disease_models <- disease %>%
  select(hgnc_id, do_id, mouse_genotype_id) %>%
  filter(!is.na(mouse_genotype_id)) %>%
  separate_rows(mouse_genotype_id, sep = "\\|")

head(disease_models)
nrow(disease_models)
anyDuplicated(disease_models)
length(unique(disease_models$mouse_genotype_id))
sum(is.na(disease_models$mouse_genotype_id))

write.csv(disease_models,
          "Disease_models.csv",
          row.names = FALSE)


# Merge mouse Ensembl genes and add missing IDs from the mapping file

homology <- read.csv("homology_sql.csv")
zebrafish <- read.csv("zebrafish_homology_sql.csv")
mapping <- read.csv("Mouse_gene_mapping.csv")

cols <- c("mouse_ensembl_id", "mouse_gene_name")

mouse_genes <- unique(rbind(
  homology[, cols],
  zebrafish[, cols]
))

extra_genes <- mapping[
  !mapping$mouse_ensembl_id %in% mouse_genes$mouse_ensembl_id,
  "mouse_ensembl_id",
  drop = FALSE
]

extra_genes$mouse_gene_name <- NA_character_

mouse_genes <- rbind(mouse_genes, extra_genes)

nrow(mouse_genes)
anyDuplicated(mouse_genes$mouse_ensembl_id)
sum(is.na(mouse_genes$mouse_gene_name))

write.csv(mouse_genes,
          "Mouse_ensembl_genes.csv",
          row.names = FALSE,
          na = "")


# Merge homologous genes and assign species IDs

homology <- read.csv("homology_sql.csv")
zebrafish <- read.csv("zebrafish_homology_sql.csv")

cols <- c("homolog_ensembl_id",
          "homolog_name",
          "species_name")

homology_genes <- unique(rbind(
  homology[, cols],
  zebrafish[, cols]
))

homology_genes$species_id <- match(
  homology_genes$species_name,
  c("human", "gibbon", "zebrafish")
)

homology_genes$species_name <- NULL

nrow(homology_genes)
anyDuplicated(homology_genes$homolog_ensembl_id)
sum(is.na(homology_genes$species_id))

write.csv(homology_genes,
          "Homology_genes.csv",
          row.names = FALSE,
          na = "")



# Combine homology records from both files

homology <- read.csv("homology_sql.csv")
zebrafish <- read.csv("zebrafish_homology_sql.csv")

cols <- c("mouse_ensembl_id",
          "homolog_ensembl_id",
          "last_common_ancestor",
          "homology_type",
          "percent_identity")

homology_type <- rbind(
  homology[, cols],
  zebrafish[, cols]
)

nrow(homology_type)
anyDuplicated(
  homology_type[, c("mouse_ensembl_id", "homolog_ensembl_id")]
)

write.csv(homology_type,
          "Homology_type.csv",
          row.names = FALSE)
