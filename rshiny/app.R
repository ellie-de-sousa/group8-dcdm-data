library(shiny)
library(ggplot2)
library(plotly)

P_CAP <- 1e-40   # p-values reported as 0 are plotted as if p = 1e-40 not to loose them

load_data <- function(path) {
  d <- read.csv(path, na.strings = c("", "NA"))
  d <- d[!is.na(d$gene_symbol) & !is.na(d$parameter_stable_id) & !is.na(d$p_value), ]
  d$procedure <- sub("_[0-9]+_[0-9]+$", "", d$parameter_stable_id)
  d$p_zero    <- d$p_value == 0
  d$neglog10p <- -log10(pmax(d$p_value, P_CAP))
  d
}

impc       <- load_data("data/cleaned_data.csv")
genes      <- sort(unique(impc$gene_symbol))
thresholds <- c("0.05" = 0.05, "0.001" = 0.001, "0.0001 (IMPC standard)" = 1e-4,
                "None (show all)" = 1)



status_colours <- c("Not significant" = "grey65", "Significant" = "#D7301F",
                    "p reported as 0" = "black", "All tests" = "steelblue")
p_status <- function(p, threshold) {
  if (threshold >= 1) return(ifelse(p == 0, "p reported as 0", "All tests"))
  ifelse(p == 0, "p reported as 0", ifelse(p < threshold, "Significant", "Not significant"))
}

# Phenotype dropdown: shows "name [ID]", returns the ID
params <- unique(impc[, c("parameter_stable_id", "parameter_name")])
param_choices <- setNames(params$parameter_stable_id,
                          paste0(params$parameter_name, " [", params$parameter_stable_id, "]"))
param_choices <- param_choices[order(names(param_choices))]
most_tested   <- names(which.max(table(impc$parameter_stable_id)))


# Plot 3: Gene x procedure matrix for clustering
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






# Plot 1: every phenotype tested on one gene
plot_gene <- function(d, threshold) {
  d$status <- p_status(d$p_value, threshold)
  d$hover <- paste0(d$parameter_name, "<br>", d$parameter_stable_id,
                    "<br>p = ", signif(d$p_value, 3),
                    "<br>Allele: ", d$allele_symbol)
  
  ggplot(d, aes(x = procedure, y = neglog10p, colour = status, text = hover)) +
    geom_point(position = position_jitter(width = 0.25, height = 0, seed = 1)) +
    geom_hline(yintercept = -log10(threshold), linetype = "dashed") +
    scale_colour_manual(values = status_colours) +
    labs(x = NULL, y = "-log10(p)", colour = NULL,
         title = paste0(d$gene_symbol[1], ": ", nrow(d), " tests, ",
                        sum(d$p_value < threshold), " significant")) +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
}

# Plot 2: all genes tested for one phenotype
plot_phenotype <- function(d, threshold, top_n, title) {
  d <- head(d, top_n)
  d$status <- p_status(d$p_value, threshold)
  d$hover  <- paste0(d$gene_symbol, "<br>p = ", signif(d$p_value, 3))
  
  ggplot(d, aes(x = neglog10p, y = reorder(gene_symbol, neglog10p), colour = status, text = hover)) +
    geom_segment(aes(x = 0, xend = neglog10p, yend = reorder(gene_symbol, neglog10p))) +
    geom_point(size = 3) +
    { if (threshold < 1) geom_vline(xintercept = -log10(threshold), linetype = "dashed") } +
    scale_colour_manual(values = status_colours) +
    labs(x = "-log10(p)", y = NULL, colour = NULL, title = title) +
    theme_minimal()
}


ui <- navbarPage(
  "IMPC Phenotype Explorer",
  tabPanel("Gene",
           sidebarLayout(
             sidebarPanel(
               selectInput("gene", "Knockout gene", choices = genes, selected = "Prkab2"),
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
               selectInput("phenotype", "Phenotype parameter", choices = param_choices, selected = most_tested),
               selectInput("pheno_threshold", "Significance threshold (p <)", choices = thresholds),
               sliderInput("top_n", "Show top N genes", min = 10, max = 100, value = 30, step = 10)
             ),
             mainPanel(plotlyOutput("pheno_plot", height = "600px"))
           )
  ),
  tabPanel("Clusters",
           sidebarLayout(
             sidebarPanel(
               selectInput("procs", "Procedures to cluster on", choices = colnames(score_matrix),
                           selected = colnames(score_matrix), multiple = TRUE),
               numericInput("clusters", "Cluster count", 6, min = 2, max = 12),
               selectInput("cluster_gene", "Find a gene", choices = rownames(score_matrix), selected = "Prkab2"),
               textOutput("cluster_members")
             ),
             mainPanel(
               plotlyOutput("cluster_plot", height = "600px"),
               h4("Cluster summary"),
               tableOutput("cluster_table")
             )
           )
  )
)

server <- function(input, output, session) {
  
  threshold <- reactive(as.numeric(input$threshold))
  
  #Plot 1
  
  observeEvent(input$gene, {
    d <- impc[impc$gene_symbol == input$gene, ]
    updateSelectInput(session, "strain",     choices = c("All", sort(unique(d$strain_name))))
    updateSelectInput(session, "life_stage", choices = c("All", sort(unique(d$mouse_life_stage))))
  })
  
  gene_data <- reactive({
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
    d <- d[, c("parameter_name", "parameter_stable_id", "procedure", "p_value")]
    d <- d[order(d$p_value), ]
    d$p_value <- formatC(d$p_value, format = "e", digits = 2)
    d
  })
  
  
  # Plot 2
  pheno_data <- reactive({
    d <- impc[impc$parameter_stable_id == input$phenotype, ]
    d <- aggregate(p_value ~ gene_symbol, data = d, FUN = min)
    d$neglog10p <- -log10(pmax(d$p_value, P_CAP))
    d[order(d$p_value), ]
  })
  
  output$pheno_plot <- renderPlotly({
    title <- names(param_choices)[param_choices == input$phenotype]
    p <- plot_phenotype(pheno_data(), as.numeric(input$pheno_threshold), input$top_n,
                        paste0(title, ": ", nrow(pheno_data()), " genes tested"))
    ggplotly(p, tooltip = "text")
  })
  
  # Plot 3
  selectedData <- reactive({
    validate(need(length(input$procs) >= 2, "Pick at least two procedures."))
    score_matrix[, input$procs, drop = FALSE]
  })
  
  clusters <- reactive({
    set.seed(1)   # k-means starts from random centres; fixed so results are reproducible
    kmeans(selectedData(), centers = input$clusters, nstart = 25)
  })
  
  output$cluster_plot <- renderPlotly({
    pca <- prcomp(selectedData())
    d <- data.frame(gene = rownames(selectedData()), PC1 = pca$x[, 1], PC2 = pca$x[, 2],
                    cluster = factor(clusters()$cluster))
    p <- ggplot(d, aes(PC1, PC2, colour = cluster, text = gene)) +
      geom_point(alpha = 0.7) +
      geom_point(data = d[d$gene == input$cluster_gene, ], colour = "black", size = 4, shape = 1) +
      labs(title = paste(nrow(d), "genes clustered on", ncol(selectedData()), "procedures")) +
      theme_minimal()
    ggplotly(p, tooltip = "text")
  })
  
  output$cluster_table <- renderTable({
    cl <- clusters()$cluster
    do.call(rbind, lapply(sort(unique(cl)), function(k) {
      means <- colMeans(selectedData()[cl == k, , drop = FALSE])
      data.frame(Cluster = k, Genes = sum(cl == k),
                 `Strongest procedures` = paste(head(names(sort(means, decreasing = TRUE)), 3), collapse = ", "),
                 check.names = FALSE)
    }))
  })
  
  output$cluster_members <- renderText({
    cl <- clusters()$cluster
    k <- cl[input$cluster_gene]
    mates <- names(cl)[cl == k]
    paste0(input$cluster_gene, " is in cluster ", k, " (", length(mates), " genes): ",
           paste(head(mates, 30), collapse = ", "), if (length(mates) > 30) ", ...")
  })
  
}

shinyApp(ui, server)
