# Database schema explanation – Group 8

I've put together a database schema with 22 tables based on our two previous designs and the cleaned CSV files. I've kept the parameter, procedure, human disease and homology tables and combined them with the experimental data structure, including genes, alleles, strains, life stages and tissue expression.

## What I've changed or added

- Moved the parameter ID directly into the `Analyses` table as a foreign key, since each analysis record has one parameter and we don't need a separate linking table for this.
- Simplified `Parameter_versions` so that it only stores the original parameter IDs and their corresponding `parameterId`, rather than repeating the parameter names, descriptions and procedure information.
- Added `Parameter_groups` and `Parameter_group_membership` for the six parameter categories. Weight, Images and Brain are required by the assignment, and I've also included the three groups we chose: Immune, Cardiovascular and Bone. A parameter can belong to more than one group.
- Added `Mouse_gene_mapping` to connect the MGI IDs used in our experimental data with the Ensembl IDs used in the homology data.
- Moved `source_file` out of `Analyses` into a new `Source_files` table, linked one-to-one to `Analyses` through `analysis_id` (which is both the primary and foreign key in `Source_files`).
- Removed `mouse_symbol` from `Human_genes`, since we can get the mouse gene symbol from `Genes.gene_symbol` by matching `Human_genes.MGI_mouse_id` with `Genes.gene_accession_id`. We kept `human_symbol` because it refers to the human gene.
- Adjusted some primary keys, foreign keys, data types and relationships between tables.

## How the schema is organised

I've split the diagram into five colour-coded sections to make it easier to follow:

- **Green – Experimental data:** This is the main part of the database. We can look up a mouse gene, its allele, strain and life stage, the parameters tested, their p-values and the LacZ expression information for different tissues. The `Analyses` table connects to the blue section through `parameterId` and to the gene-related sections through `Genes`. The source filename is now stored separately in `Source_files`, linked to each analysis through `analysis_id`.
- **Blue – Phenotype parameters and procedures:** This tells us what was measured, which procedure was used and which group(s) each parameter belongs to. For example, we can use the Weight group to find weight-related measurements across different procedures. This section connects to `Analyses` through `parameterId`, so we can also filter the experimental results by parameter group.
- **Yellow – Human disease information:** This allows us to look up human genes, their associated diseases and any listed mouse disease model genotypes. It connects to `Genes` through the mouse MGI ID in `Human_genes`, so we can find disease associations for the genes in our experimental data. We can also get the mouse gene symbol from `Genes` instead of storing it again in `Human_genes`.
- **Red – Homology data:** This is our bespoke task section. We can look up homologous genes across different species, their homology type, last common ancestor and percentage identity. The separate `Species` table means we can add more species later without changing the table structure. We can also keep homology data for mouse genes that aren't in our experimental dataset.
- **Dark blue – Gene ID mapping:** This is the bridge between the green and red sections. Our experimental data uses MGI IDs, while the homology data uses Ensembl IDs. We need to download and check the corresponding IDs from the MGI database (e.g. using the MGI Batch Query) to populate this table. Once the mappings are in place, we can query both the experimental results and homology information for the same mouse gene.

