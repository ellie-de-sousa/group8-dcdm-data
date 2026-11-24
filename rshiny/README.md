# IMPC Phenotype Explorer (Group 8 RShiny dashboard)

Hi, this is the interactive dashboard for the cleaned IMPC phenotype scores.

1.  **Gene tab:** all phenotype scores for a chosen knockout gene.
2.  **Phenotype tab:** scores for a chosen phenotype across all knockout genes.
3.  **Clusters tab:** groups of genes with similar phenotype-score profiles.

## How to run

``` r
install.packages(c("shiny", "ggplot2", "plotly"))   # once
shiny::runApp("shiny_app")                           # from the repo folder
```

Or open `shiny_app/app.R` in RStudio and click **Run App**.

The app reads `data/cleaned_data.csv`, which is a copy of the group's cleaned dataset (`data_cleaning/cleaned_data.csv`). If the cleaned data changes, copy the new version into `shiny_app/data/`.

## Data preparation (done when the app starts and the original CSV is never changed)

| Step | What | Why |
|------------------------|------------------------|------------------------|
| Blank cells | read as missing (`na.strings = c("", "NA")`) | so blanks don't appear as empty filter options |
| Incomplete rows | rows with no gene symbol, parameter ID or p-value are excluded (584 of 27,313 rows) | they cannot be plotted |
| Procedure | taken from the parameter ID by removing the last two number blocks (`IMPC_HEM_002_001` → `IMPC_HEM`) | used to group and cluster parameters |
| Score | `-log10(p)`, so a higher value means stronger evidence | standard scale for p-values |
| p = 0 | 191 rows report p = 0. `p_value` is kept as 0, but for plotting it is capped at p = 1e-40 (score 40) and shown as a black point labelled "p reported as 0" | -log10(0) is infinite; dropping them would hide the strongest results |

## Tabs

### Gene

-   Jittered dot plot of every test on the selected gene: procedure on the x-axis, -log10(p) on the y-axis.
-   Colours: grey = not significant, red = significant, black = p reported as 0.
-   Filters for strain and life stage list only the options available for the selected gene.
-   The table below lists the significant tests, or all tests when the threshold is "None".
-   A gene tested more than once on the same parameter (different allele or life stage) appears as separate points. Hover to see details.

### Phenotype

-   Lollipop chart of genes ranked by -log10(p) for the selected parameter, with a slider for the top N genes.
-   The dropdown shows "parameter name [ID]", because parameter names are reused by different centres.
-   One point per gene: if a gene was tested more than once, its smallest p-value is shown.
-   741 of the 1,772 parameters have p = 1 for every gene tested, so all points sit at 0.

### Clusters

1.  **Matrix:** genes × procedures, where each cell is the gene's strongest result (max -log10 p) in that procedure.

2.  **Filters:**

    -   procedures tested in at least 20 genes
    -   genes tested in at least 3 procedures, with p \< 0.05 in at least 2 of them (553 genes)

3.  **Untested combinations = 0**, i.e. treated as no evidence of an effect (p = 1).

4.  **Scores are capped at 10,** so a few extreme p-values do not dominate.

5.  **k-means** (`set.seed(1)`, `nstart = 25`) on the procedures selected in the sidebar, with an adjustable cluster count.

6.  **Plot:** genes on the first two principal components, coloured by cluster. The "Find a gene" choice is circled, and its cluster-mates are listed.

7.  **Cluster summary table:** the 3 procedures with the highest mean score in each cluster.

## Significance threshold

The options are 0.05, 0.001, 0.0001 and "None (show all)". 0.0001 is the threshold IMPC uses for calling significant phenotypes. With around 100 tests per gene, p \< 0.05 would give about 5 false positives per gene by chance.
