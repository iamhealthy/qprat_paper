library(tidyplots)
library(qprat)

# Collect file names
file_path <- "aspc_ki67/02_qpproj_tissue_cellDetection_ki67AndCytokeratinThreshold/04_detections/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = "[.]csv$"
)

file_names

# Image #4 is out of focus at the top-left part, so delete this one
file_names <- file_names[-4]
file_names

# Read into a df
df <- file_names |>
  purrr::map(
    .f = \(x) {
      readr::read_csv(x, show_col_types = FALSE)
    },
    .progress = TRUE
  ) |>
  purrr::list_rbind() |>
  dplyr::mutate(
    # factor levels by first appearance
    Image = forcats::fct_inorder(Image)
  )

image_names <- df |>
  dplyr::pull(Image) |>
  levels()

image_names

# Find the thresholds of cytokeratin ####

bin_width <- 30 # tailored
column_name <- "Cytoplasm: cytokeratin: Median"

cytokeratin_p0 <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count") |> 
  adjust_size(width = 150)
cytokeratin_p0

# Zoom in (i.e. setting x axis limits)
first_peak_left <- 0 # tailored
first_peak_right <- 4000 # tailored

cytokeratin_plot <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count")
cytokeratin_plot

## Generate a new df with aligned histogram ####

# Image with expert-determined threshold for markers/channels
ref_image <- image_names[1]

bin_proportions <- c(0.33, 0.15, 0.1, 0.05, 0.025)
correspond_bins <- ((first_peak_right - first_peak_left) / bin_width * bin_proportions) |> 
  ceiling()
correspond_bins

cytokeratin_aligns <- bin_proportions |> 
  purrr::map(
    .f = \(x) {
      df_align <- df |>
        qprat::hist_align_df(
          column_name = !!rlang::sym(column_name),
          first_peak_left = first_peak_left,
          first_peak_right = first_peak_right,
          bin_width = bin_width,
          bin_proportion = x,
          ref_image = ref_image
        )
      
      bin_number <- ((first_peak_right - first_peak_left) / bin_width * x) |> ceiling()

      plot_align <- df_align |>
        dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
        tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |>
        add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
        add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
        add_title(
          title = paste0(
            "Bin proportion: ", 
            round(x * 100, digits = 1), "% ",
            "(", bin_number, " bins)")) |> 
        adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
        adjust_legend_position(position = "top") |> 
        adjust_y_axis_title(title = "Count") |> 
        adjust_x_axis_title(title = paste0(column_name, " (alignment)"))

      return(plot_align)
    }
  )

file_path_save <- "aspc_ki67/02_qpproj_tissue_cellDetection_ki67AndCytokeratinThreshold/05_detectionsThreshold/"
if (!fs::dir_exists(file_path_save)) {fs::dir_create(file_path_save)}

(patchwork::wrap_plots(c(list(cytokeratin_plot), cytokeratin_aligns), ncol = 2, guides = "collect") & 
  ggplot2::theme(legend.position = "bottom")) |> 
  save_plot(
    stringr::str_glue("{file_path_save}cytokeratin_histogram_alignments.svg"),
    width = 140, height = 210
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}cytokeratin_histogram_alignments.pdf"),
    width = 140, height = 210
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}cytokeratin_histogram_alignments.tif"),
    width = 140, height = 210, dpi = 300
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}cytokeratin_histogram_alignments.png"),
    width = 140, height = 210, dpi = 300
  )

# For notification and reward
beepr::beep(sound = 8)