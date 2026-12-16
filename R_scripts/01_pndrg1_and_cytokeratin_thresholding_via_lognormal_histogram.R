library(tidyplots)

# Collect file names
file_path <- "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/09_detectionsThresholdLogNormal/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = "results[.]txt$"
)

file_names

tidyplots_options()

# pNDRG1 ####

pndrg1_df <- file_names[stringr::str_detect(file_names, stringr::fixed("pNDRG1"))] |> 
  readr::read_tsv(show_col_types = FALSE)

pndrg1_plot <- pndrg1_df |> 
  tidyplot(x = x, y = probability, color = sample) |> 
  add_area(alpha = 0.2) |> 
  add(ggplot2::geom_line(
    ggplot2::aes(y = pdf), 
    linewidth = 1)) |> 
  adjust_x_axis_title(title = "Cell: pNDRG1: Max") |> 
  adjust_y_axis_title(title = "Probability") |> 
  adjust_legend_title(title = "Image") |> 
  adjust_legend_position(position = "top")

pndrg1_plot_x_limit <- pndrg1_plot |> 
  adjust_x_axis(limits = c(500, 2000))

# cytokeratin ####

cytokeratin_df <- file_names[stringr::str_detect(file_names, stringr::fixed("cytokeratin"))] |> 
  readr::read_tsv(show_col_types = FALSE)

cytokeratin_plot <- cytokeratin_df |> 
  tidyplot(x = x, y = probability, color = sample) |> 
  add_area(alpha = 0.2) |> 
  add(ggplot2::geom_line(
    ggplot2::aes(y = pdf), 
    linewidth = 1)) |> 
  adjust_x_axis_title(title = "Cytoplasm: cytokeratin: Median") |> 
  adjust_y_axis_title(title = "Probability") |> 
  adjust_legend_title(title = "Image") |> 
  adjust_legend_position(position = "top")

cytokeratin_plot_x_limit <- cytokeratin_plot |> 
  adjust_x_axis(limits = c(0, 3000))

(patchwork::wrap_plots(
  pndrg1_plot, pndrg1_plot_x_limit, cytokeratin_plot, cytokeratin_plot_x_limit,
  guides = "collect"
) &
  ggplot2::theme(
    legend.position = "top"
  )) |> 
  save_plot(
    stringr::str_glue("{file_path}pndrg1_cytokeratin_lognormal.svg"),
    width = 140,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}pndrg1_cytokeratin_lognormal.pdf"),
    width = 140,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}pndrg1_cytokeratin_lognormal.tif"),
    width = 140,
    height = 140,
    dpi = 300
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}pndrg1_cytokeratin_lognormal.png"),
    width = 140,
    height = 140,
    dpi = 300
  )

# For notification and reward
beepr::beep(sound = 8)
