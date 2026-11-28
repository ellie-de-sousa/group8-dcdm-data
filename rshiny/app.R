# IMPC Phenotype Explorer RShiny - Group 8
# RShiny dashboard for the cleaned IMPC phenotype scores:
#   Gene tab      - all phenotype scores for one knockout gene
#   Phenotype tab - all knockout genes' scores for one phenotype
#   Clusters tab  - groups of genes with similar phenotype-score profiles


# Data loading and preparation ----

library(shiny)
library(ggplot2)
library(plotly)
library(pheatmap)

# p = 0 cannot be shown on a -log10 scale (infinite), so for plotting only
# these values are set to P_CAP; p_value itself keeps the reported 0.
P_CAP <- 1e-40

load_data <- function(path) {
  # Blank cells become NA so they don't appear as empty filter options
  d <- read.csv(path, na.strings = c("", "NA"))
  # Rows without a gene, parameter or p-value cannot be plotted
  d <- d[!is.na(d$gene_symbol) & !is.na(d$parameter_stable_id) & !is.na(d$p_value), ]
  # Procedure = parameter ID minus its last two number blocks (IMPC_HEM_002_001 -> IMPC_HEM)
  d$procedure <- sub("_[0-9]+_[0-9]+$", "", d$parameter_stable_id)
  # Flag p = 0 so plots can mark these points separately
  d$p_zero <- d$p_value == 0
  d$neglog10p <- -log10(pmax(d$p_value, P_CAP))
  d
}

impc  <- load_data("data/cleaned_data.csv")
genes <- sort(unique(impc$gene_symbol))

# Phenotype names are reused by different centres/pipelines, so the Phenotype tab
# lists names first and lets the user pick one version (parameter ID) or all of them
param_names <- sort(unique(impc$parameter_name))


# Shared plot settings ----

# Threshold options; 0.05 is the default; "None" (= 1) turns off significance colouring.
thresholds <- c("0.05" = 0.05, "0.001" = 0.001, "0.0001 (IMPC standard)" = 1e-4,
                "None (show all)" = 1)

# Colours used by Plot 1 and Plot 2
status_colours <- c("Not significant" = "grey65", "Significant" = "#D7301F",
                    "p reported as 0" = "black", "All tests" = "steelblue")

# Classify each test for colouring; p = 0 always gets its own label
p_status <- function(p, threshold) {
  if (threshold >= 1) return(ifelse(p == 0, "p reported as 0", "All tests"))
  ifelse(p == 0, "p reported as 0", ifelse(p < threshold, "Significant", "Not significant"))
}


# Clustering matrix ----
# Rows = genes, columns = procedures, cell = strongest result (max -log10 p).
# Filters keep only informative data:procedures tested in >= 20 genes + genes tested in >= 3 
# procedures with p < 0.05 in >= 2 of them.
# Untested gene-procedure pairs are set to 0 (no evidence of an effect),
# and scores are capped at 10 so a few extreme p-values don't dominate.

build_matrix <- function(d, min_genes = 20, min_procs = 3, min_sig = 2, cap = 10) {
  m <- tapply(d$neglog10p, list(d$gene_symbol, d$procedure), max)
  tested <- !is.na(m)

  keep_procs <- colSums(tested) >= min_genes
  m <- m[, keep_procs]
  tested <- tested[, keep_procs]

  keep_genes <- rowSums(tested) >= min_procs & rowSums(m >= -log10(0.05), na.rm = TRUE) >= min_sig
  m <- m[keep_genes, ]

  m[is.na(m)] <- 0   # untested = no evidence of an effect
  pmin(m, cap)       # cap extreme scores
}

score_matrix <- build_matrix(impc)


# Procedure names ----
# Readable labels, e.g. "Hematology (IMPC_HEM)". Centre-specific codes (e.g. MGP_IMM)
# borrow the IMPC name with the same ending; the code is kept in the label so the
# source is still visible. Procedures with no name in the file keep their code.

proc_names <- read.csv("data/procedures.csv")
proc_names <- setNames(proc_names$name, proc_names$procedure_id)

proc_label <- function(code) {
  name <- proc_names[code]
  borrowed <- proc_names[paste0("IMPC_", sub(".*_", "", code))]
  name[is.na(name)] <- borrowed[is.na(name)]
  ifelse(is.na(name), code, paste0(name, " (", code, ")"))
}

proc_choices <- setNames(colnames(score_matrix), proc_label(colnames(score_matrix)))


# Plot 1 ----
# One point per test; x = procedure, y = -log10(p).
# Points are jittered sideways (fixed seed) so tests in the same procedure don't overlap.

plot_gene <- function(d, threshold) {
  d$status <- p_status(d$p_value, threshold)
  d$hover <- paste0(d$parameter_name, "<br>", d$parameter_stable_id,
                    "<br>Procedure: ", proc_label(d$procedure),
                    "<br>p = ", signif(d$p_value, 3),
                    "<br>Allele: ", d$allele_symbol)

  ggplot(d, aes(x = procedure, y = neglog10p, colour = status, text = hover)) +
    geom_point(position = position_jitter(width = 0.25, height = 0, seed = 1)) +
    { if (threshold < 1) geom_hline(yintercept = -log10(threshold), linetype = "dashed") } +
    scale_colour_manual(values = status_colours) +
    labs(x = NULL, y = "-log10(p)", colour = NULL,
         title = paste0(d$gene_symbol[1], ": ", nrow(d), " tests, ",
                        sum(d$status == "Significant"), " significant")) +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
}


# Plot 2 ----
# Lollipop chart rather than bars, so genes with p = 1 (score 0) remain visible.

plot_phenotype <- function(d, threshold, top_n, title) {
  d <- head(d, top_n)
  d$status <- p_status(d$p_value, threshold)
  d$hover  <- paste0(d$gene_symbol, "<br>", d$parameter_stable_id, "<br>p = ", signif(d$p_value, 3))

  ggplot(d, aes(x = neglog10p, y = reorder(gene_symbol, neglog10p), colour = status, text = hover)) +
    geom_segment(aes(x = 0, xend = neglog10p, yend = reorder(gene_symbol, neglog10p))) +
    geom_point(size = 3) +
    { if (threshold < 1) geom_vline(xintercept = -log10(threshold), linetype = "dashed") } +
    scale_colour_manual(values = status_colours) +
    labs(x = "-log10(p)", y = NULL, colour = NULL, title = title) +
    theme_minimal()
}


# User interface ----
# selectizeInput with maxOptions: default dropdowns only list 1,000 options.

ui <- navbarPage(
  "IMPC Phenotype Explorer",

  tabPanel("Gene",
           sidebarLayout(
             sidebarPanel(
               selectizeInput("gene", "Knockout gene", choices = genes, selected = "Prkab2",
                              options = list(maxOptions = 5000)),
               selectInput("threshold", "Significance threshold (p <)", choices = thresholds),
               selectInput("strain", "Strain", choices = "All"),
               selectInput("life_stage", "Life stage", choices = "All")
             ),
             mainPanel(
               plotlyOutput("gene_plot", height = "500px"),
               h4("Phenotype tests"),
               tableOutput("gene_table")
             )
           )
  ),

  tabPanel("Phenotype",
           sidebarLayout(
             sidebarPanel(
               selectizeInput("pheno_name", "Phenotype", choices = param_names, selected = "Glucose",
                              options = list(maxOptions = 5000)),
               selectInput("pheno_version", "Version (parameter ID)", choices = "All"),
               selectInput("pheno_threshold", "Significance threshold (p <)", choices = thresholds),
               sliderInput("top_n", "Show top N genes", min = 10, max = 100, value = 30, step = 10)
             ),
             mainPanel(plotlyOutput("pheno_plot", height = "600px"))
           )
  ),

  tabPanel("Clusters",
           sidebarLayout(
             sidebarPanel(
               sliderInput("n_genes", "Genes shown (strongest overall signal)", min = 20, max = 150, value = 60, step = 10),
               sliderInput("clusters", "Number of clusters", min = 2, max = 10, value = 5),
               selectInput("cl_threshold", "Show procedures with a hit at p <", choices = thresholds),
               selectInput("procs", "Procedures to cluster on", choices = proc_choices,
                           selected = proc_choices, multiple = TRUE)
             ),
             mainPanel(
               plotOutput("cluster_heatmap", height = "1000px"),
               h4("Cluster summary"),
               tableOutput("cluster_table")
             )
           )
  )
)


# Server ----
# req() pauses a block while a dropdown is empty (e.g. while the user is typing), instead of crashing the app.

server <- function(input, output, session) {

  threshold <- reactive(as.numeric(input$threshold))

  # Plot 1
  # Strain/life-stage options are updated to those available for the chosen gene
  observeEvent(input$gene, {
    req(input$gene)
    d <- impc[impc$gene_symbol == input$gene, ]
    updateSelectInput(session, "strain",     choices = c("All", sort(unique(d$strain_name))))
    updateSelectInput(session, "life_stage", choices = c("All", sort(unique(d$mouse_life_stage))))
  })

  gene_data <- reactive({
    req(input$gene)
    d <- impc[impc$gene_symbol == input$gene, ]
    if (input$strain != "All")     d <- d[d$strain_name %in% input$strain, ]
    if (input$life_stage != "All") d <- d[d$mouse_life_stage %in% input$life_stage, ]
    d
  })

  output$gene_plot <- renderPlotly({
    validate(need(nrow(gene_data()) > 0, "No tests for this gene with these filters."))
    ggplotly(plot_gene(gene_data(), threshold()), tooltip = "text")
  })

  output$gene_table <- renderTable({
    d <- gene_data()
    if (threshold() < 1) d <- d[d$p_value < threshold(), ]
    validate(need(nrow(d) > 0, "No tests pass this threshold."))
    d <- d[, c("analysis_id", "parameter_name", "parameter_stable_id", "procedure", "p_value")]
    d <- d[order(d$p_value), ]
    d$p_value <- formatC(d$p_value, format = "e", digits = 2)
    d
  })

  # Plot 2
  # When the phenotype name changes, list its versions (IDs) with their procedure
  observeEvent(input$pheno_name, {
    req(input$pheno_name)
    ids <- unique(impc$parameter_stable_id[impc$parameter_name == input$pheno_name])
    labels <- paste0(ids, " - ", proc_label(sub("_[0-9]+_[0-9]+$", "", ids)))
    updateSelectInput(session, "pheno_version", choices = c("All versions" = "All", setNames(ids, labels)))
  })

  pheno_data <- reactive({
    req(input$pheno_name)
    d <- impc[impc$parameter_name == input$pheno_name, ]
    if (input$pheno_version != "All") d <- d[d$parameter_stable_id == input$pheno_version, ]
    # A gene may have several tests of one phenotype (different versions, life stages or strains); keep its strongest (smallest p) result.
    d <- d[order(d$p_value), ]
    d[!duplicated(d$gene_symbol), ]
  })

  output$pheno_plot <- renderPlotly({
    validate(need(nrow(pheno_data()) > 0, "No genes for this selection."))
    version <- if (input$pheno_version == "All") "all versions" else input$pheno_version
    p <- plot_phenotype(pheno_data(), as.numeric(input$pheno_threshold), input$top_n,
                        paste0(input$pheno_name, " (", version, "): ", nrow(pheno_data()), " genes tested"))
    ggplotly(p, tooltip = "text")
  })

  # Plot 3: hierarchical clustering heatmap (hclust + pheatmap)
  # Show the genes with the strongest overall signal on the chosen procedures,
  # and only procedures with a hit below the chosen p among those genes.
  cluster_data <- reactive({
    validate(need(length(input$procs) >= 2, "Pick at least two procedures."))
    m <- score_matrix[, input$procs, drop = FALSE]
    top <- names(sort(rowSums(m), decreasing = TRUE))[1:min(input$n_genes, nrow(m))]
    m <- m[top, , drop = FALSE]
    m[, apply(m, 2, max) > -log10(as.numeric(input$cl_threshold)), drop = FALSE]
  })

  gene_tree <- reactive({
    m <- cluster_data()
    validate(need(ncol(m) >= 2 && nrow(m) > input$clusters,
                  "Too few genes or procedures for this many clusters."))
    hclust(dist(m), method = "ward.D2")
  })

  clusters <- reactive(cutree(gene_tree(), k = input$clusters))

  output$cluster_heatmap <- renderPlot({
    m  <- cluster_data()
    cl <- clusters()
    pheatmap(m, cluster_rows = gene_tree(), cutree_rows = input$clusters,
             annotation_row = data.frame(Cluster = factor(cl), row.names = names(cl)),
             labels_col = proc_label(colnames(m)),
             color = colorRampPalette(c("white", "orange", "darkred"))(50),
             border_color = NA,
             fontsize_row = 7, fontsize_col = 7,
             main = paste(nrow(m), "genes x", ncol(m), "procedures (strongest result, max -log10 p)"))
  })

  # Cluster summary: size, the 3 procedures with the highest mean score, and members
  output$cluster_table <- renderTable({
    m  <- cluster_data()
    cl <- clusters()
    do.call(rbind, lapply(sort(unique(cl)), function(k) {
      means <- colMeans(m[cl == k, , drop = FALSE])
      data.frame(Cluster = k, Genes = sum(cl == k),
                 `Strongest procedures` = paste(proc_label(head(names(sort(means, decreasing = TRUE)), 3)), collapse = ", "),
                 Members = paste(head(names(cl)[cl == k], 15), collapse = ", "),
                 check.names = FALSE)
    }))
  })
}

shinyApp(ui, server)
