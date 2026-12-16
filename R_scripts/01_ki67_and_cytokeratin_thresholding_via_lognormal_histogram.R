library(tidyplots)

# Collect file names
file_path <- "aspc_ki67/05_qpproj_tissue_cellDetection_ki67AndCytokeratinThresholdUsingLogNormal/09_detectionsThresholdLogNormal/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = "results[.]txt$"
)

file_names

tidyplots_options()

# ki67 ####

ki67_df <- file_names[stringr::str_detect(file_names, stringr::fixed("ki67_"))] |> 
  readr::read_tsv(show_col_types = FALSE)

ki67_plot <- ki67_df |> 
  tidyplot(x = x, y = probability, color = sample) |> 
  add_area(alpha = 0.2) |> 
  add(ggplot2::geom_line(
    ggplot2::aes(y = pdf), 
    linewidth = 1)) |> 
  adjust_x_axis_title(title = "Nucleus: Ki67: Max") |> 
  adjust_y_axis_title(title = "Probability") |> 
  adjust_legend_title(title = "Image") |> 
  adjust_colors(labels = paste0("#", c(1:3, 5))) |> #4 is #5 actually
  adjust_legend_position(position = "top")

ki67_plot_x_limit <- ki67_plot |> 
  adjust_x_axis(limits = c(200, 2000))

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
  adjust_colors(labels = paste0("#", c(1:3, 5))) |> #4 is #5 actually
  adjust_legend_position(position = "top")

cytokeratin_plot_x_limit <- cytokeratin_plot |> 
  adjust_x_axis(limits = c(500, 10000))

(patchwork::wrap_plots(
  ki67_plot, ki67_plot_x_limit, cytokeratin_plot, cytokeratin_plot_x_limit,
  guides = "collect"
) &
  ggplot2::theme(
    legend.position = "top"
  )) |> 
  save_plot(
    stringr::str_glue("{file_path}ki67_cytokeratin_lognormal.svg"),
    width = 140,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}ki67_cytokeratin_lognormal.pdf"),
    width = 140,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}ki67_cytokeratin_lognormal.tif"),
    width = 140,
    height = 140,
    dpi = 300
  ) |> 
  save_plot(
    stringr::str_glue("{file_path}ki67_cytokeratin_lognormal.png"),
    width = 140,
    height = 140,
    dpi = 300
  )

# For notification
beepr::beep(sound = 8)