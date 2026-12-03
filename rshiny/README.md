# IMPC Phenotype Explorer 

Hello, this is the short explanation of what you need to know about this interactive dashboard for RShiny, which includes:

1.  **Gene tab:** all phenotype scores for a chosen knockout gene.
2.  **Phenotype tab:** scores for a chosen phenotype across all knockout genes.
3.  **Clusters tab:** groups of genes with similar phenotype-score profiles.

## How to run

``` r
install.packages(c("shiny", "ggplot2", "plotly", "pheatmap"))   # once
shiny::runApp("shiny_app")                                     # from the repo folder
```

Or open `shiny_app/app.R` in RStudio and click **Run App**. For the best experience, use **Open in Browser**. RStudio's built-in viewer can struggle with the large dropdowns.

## Files

```
shiny_app/
├── app.R                  the whole app: data loading, plot functions, UI, server
├── README.md              this file
└── data/
    ├── cleaned_data.csv   copy of the group's cleaned dataset (data_cleaning/cleaned_data.csv)
    └── procedures.csv     procedure names (copy of outputs/procedures.csv)
```

If the cleaned data changes, copy the new `data_cleaning/cleaned_data.csv` into `shiny_app/data/`.


## Data preparation (done when the app starts and the original CSV is never tampered with)

| Item | What | Why |
|---|---|---|
| Blank cells | read as missing (`na.strings = c("", "NA")`) | so that blanks don't appear as empty filter options |
| Incomplete rows | rows with no gene symbol, parameter ID or p-value are excluded (584 of 27,313 rows) | they cannot be plotted/are ruining plotting |
| Procedure | taken from the parameter ID by removing the last two number blocks (`IMPC_HEM_002_001` → `IMPC_HEM`) | used to group and cluster parameters |
| Score | `-log10(p)`, so a higher value means stronger evidence | standard scale for p-values |
| p = 0 | 191 rows report p = 0. `p_value` is kept as 0, but for plotting it is set to `P_CAP` = 1e-40 (score 40), below the smallest real p (about 1.5e-32), and shown as a black labelled point | -log10(0) is infinite and dropping these rows would hide the strongest results |
| Procedure names | read from `procedures.csv`, e.g. "Hematology (IMPC_HEM)". Centre-specific codes (e.g. `MGP_IMM`) borrow the IMPC name with the same ending; the code stays in the label. Procedures with no name keep their code | human-readable labels |

## Tabs

### Gene

-   To find a specific gene, either choose from a dropdown menu or type it out
-   Dot plot of every test on the selected gene
-   Filters for strain and life stage list only the options available for the selected gene.
-   The table below lists the significant tests, or all tests when the threshold is "None".
-   A gene tested more than once on the same parameter (different allele or life stage) appears as separate points: hover to see details.

### Phenotype

-   Lollipop chart of genes ranked by -log10(p) for the selected parameter
-   To find a specific parameter, either choose from a drop-down menu or type it
-   The dropdown shows "parameter name [ID]", because parameter names are reused by different centres.
-   One point per gene: if a gene was tested more than once, its smallest p-value is shown.

### Clusters

-   Matrix: genes × procedures, where each cell is the gene's strongest result (max -log10 p) in that procedure.
-   Filters:
    -   procedures tested in at least 20 genes
    -   genes tested in at least 3 procedures, with p < 0.05 in at least 2 of them (553 genes)
-   Untested combinations = 0, i.e. treated as no evidence of an effect (p = 1).
-   Scores are capped at 10, so a few extreme p-values do not dominate.
-   Display: the top N genes by overall signal (slider, default 60), on the procedures selected in the sidebar. Only procedures where at least one shown gene has a hit below the chosen p are kept (default p < 0.05; "None" keeps every procedure with any signal).
-   Hierarchical clustering: Euclidean distance with Ward's method (`hclust(..., "ward.D2")`). The tree is cut into k clusters (slider, default 5).
-   Heatmap drawn with **pheatmap**. Rows are genes, columns are procedures, all clustered.
-   Cluster summary table: the size of each cluster, its 3 procedures with the highest mean score, and its members.


## Significance threshold

The options are 0.05, 0.001, 0.0001 and "None (show all)". 0.0001 is the threshold IMPC uses for calling significant phenotypes. With around 100 tests per gene, p \< 0.05 would give about 5 false positives per gene by chance.
