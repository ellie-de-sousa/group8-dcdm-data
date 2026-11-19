Cleaned data tables for group 8

Clean_parameter_2: IMPC parameters, with its name, description, the procedure it belongs to and whether it is mandatory 


Procedures.csv: IMPC procedures, its code, name and description 

Diseases.csv: every disease, with its ontology ID and name

Human_genes.csv:human genes from the disease file, with its ID, symbol, name and a matching mouse symbol and MGI ID

Gene_disease.csv: shows which genes are associated with which diseases

Disease_models.csv: mouse genotype Ids that show each gene-disease link

Homology data:

Species.csv: species that mouse genes are matched to, with an ID number and scientific name. This would be where the new species are added

Mouse_esembl_genes_clean.csv: mouse gene from the homology file that has at least one human of gibbon match, with its ensembl ID and gene name

Homology_genes_clean.csv: each human and gibbon gene that matches a mouse gene, with the ensembl ID, gene name and the ID of the species it belongs to

Homology_clean.csv: which mouse gene matches which homology genes, with the homology type, last common ancestor and percentage identity
