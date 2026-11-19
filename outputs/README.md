Cleaned data tables for group 8

Clean_parameter_2: IMPC parameters, with its name, description, the procedure it belongs to and whether it is mandatory . PK = parameterId (links to the main data), FK = procedure_id


Procedures.csv: IMPC procedures, its code, name and description. PK = procedure_id

Diseases.csv: every disease, with its ontology ID and name. PK = do_id

Human_genes.csv:human genes from the disease file, with its ID, symbol, name and a matching mouse symbol and MGI ID (links to the main datas mouse ID). PK = hgnc_id 

Gene_disease.csv: shows which genes are associated with which diseases. PK = hgnc_id + do_id (composite key), FKs = human_genes and do_id

Disease_models.csv: mouse genotype Ids that show each gene-disease link. PK = hgnc_id + do_id  mouse_genotype_id, FK = gene_disease

Homology data:

Species.csv: species that mouse genes are matched to, with an ID number and scientific name. This would be where the new species are added

Mouse_esembl_genes_clean.csv: mouse gene from the homology file that has at least one human of gibbon match, with its ensembl ID and gene name

Homology_genes_clean.csv: each human and gibbon gene that matches a mouse gene, with the ensembl ID, gene name and the ID of the species it belongs to

Homology_clean.csv: which mouse gene matches which homology genes, with the homology type, last common ancestor and percentage identity


(the composite keys are linking tables where they connect to other tables in a many-to-many relationship)
