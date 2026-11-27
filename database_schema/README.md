# Database schema

The database schema was designed using DrawDB. It contains 19 tables connected by 19 foreign key constraints and is divided into five colour-coded sections in the ERD.

🟩 **Experimental data**

 `Analyses` stores the experimental results, including the gene and allele identifiers, mouse strain, life stage, phenotype parameter and p-value. Gene and allele information is stored separately in `Genes` and `Alleles` to reduce repetition. `Source_files` records the source file for each analysis, while `Tissue_expression` stores expression results for individual tissues in long format.

🟦 **Phenotype parameters and procedures**

`Parameter` stores parameter information and links to `Procedures`. `Parameter_versions` connects the original numeric parameter IDs to the stable parameter IDs. `Parameter_groups` stores the eight phenotype groups and their inclusion criteria. `Parameter_group_membership` links parameters to groups, allowing a parameter to belong to more than one group.

🟨 **Human disease information**

`Human_genes` and `Diseases` store human gene information and Disease Ontology terms, respectively. `Gene_disease` links human genes to their associated diseases, and `Disease_models` stores the mouse genotype IDs associated with each gene–disease pair. Human genes are linked to mouse genes through their MGI IDs.

🟥 **Homology data**

`Species`, `Mouse_ensembl_genes` and `Homology_genes` store species information and gene identifiers. `Homology_type` records the relationships between mouse genes and homologous genes, including the orthology type, last common ancestor and percentage identity. The same table structure accommodates human, gibbon and zebrafish data and can be extended to additional species.

🔷 **Gene ID mapping**

`Mouse_gene_mapping` connects MGI gene IDs in the experimental and disease data to mouse Ensembl gene IDs in the homology data. The composite primary key allows multiple mappings for the same MGI ID without duplicating an identical ID pair.

