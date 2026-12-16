library(tidyplots)

#install.packages("pak")
#pak::pak("iamhealthy/qprat")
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

# Find the thresholds of ki67 ####

# Let plot fill plot pane
#tidyplots_options(width = NA, height = NA)

# Back to default (i.e. absolute dimensions in 50 mm * 50 mm)
tidyplots_options()

# Bird-view of histograms
bin_width <- 5 # tailored
column_name <- "Nucleus: Ki67: Max"

ki67_p0 <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count") |> 
  adjust_size(width = 150)
ki67_p0

# Zoom in (i.e. setting x axis limits)
first_peak_left <- 200 # tailored
first_peak_right <- 1000 # tailored

ki67_plot <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count")
ki67_plot

## Generate a new df with aligned histogram ####

# Image with expert-determined threshold for markers/channels
ref_image <- image_names[1]

df_align <- df |>
  qprat::hist_align_df(
    column_name = !!rlang::sym(column_name),
    first_peak_left = first_peak_left,
    first_peak_right = first_peak_right,
    bin_width = bin_width,
    ref_image = ref_image
  )

df_align |> names()
# Two new columns added:
# mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
# column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

ki67_plot_align <- df_align |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = paste0(column_name, " (alignment)"))
ki67_plot_align

# Threshold propagation
ref_image_threshold <- 950 # expert-determined

thresholds <- df_align |>
  qprat::hist_threshold_propagate_df(
    column_name = !!rlang::sym(column_name),
    ref_image_threshold = ref_image_threshold
  )

thresholds

file_path_save <- "aspc_ki67/02_qpproj_tissue_cellDetection_ki67AndCytokeratinThreshold/05_detectionsThreshold/"
if (!fs::dir_exists(file_path_save)) {fs::dir_create(file_path_save)}

thresholds |> 
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |> 
  readr::write_tsv(stringr::str_glue("{file_path_save}df_ki67_align_threshold.txt"))

thresholds |> 
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |> 
  writexl::write_xlsx(stringr::str_glue("{file_path_save}df_ki67_align_threshold.xlsx"))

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

df_align <- df |>
  qprat::hist_align_df(
    column_name = !!rlang::sym(column_name),
    first_peak_left = first_peak_left,
    first_peak_right = first_peak_right,
    bin_width = bin_width,
    bin_proportion = 0.1, # tailored. default: 0.33 (i.e. 33%)
    ref_image = ref_image
  )

df_align |> names()
# Two new columns added:
# mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
# column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

cytokeratin_plot_align <- df_align |>
  dplyr::mutate(Image = stringr::str_sub(Image, 19, 20)) |>
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  adjust_legend_position(position = "top") |> 
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = paste0(column_name, " (alignment)"))
cytokeratin_plot_align

# threshold propagation
ref_image_threshold <- 650 # expert-determined

thresholds <- df_align |>
  qprat::hist_threshold_propagate_df(
    column_name = !!rlang::sym(column_name),
    ref_image_threshold = ref_image_threshold
  )

thresholds

thresholds |> 
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |> 
  readr::write_tsv(stringr::str_glue("{file_path_save}df_cytokeratin_align_threshold.txt"))

thresholds |> 
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |> 
  writexl::write_xlsx(stringr::str_glue("{file_path_save}df_cytokeratin_align_threshold.xlsx"))

# Combine plots together ####
(patchwork::wrap_plots(
  ki67_plot, ki67_plot_align, ki67_plot, cytokeratin_plot, cytokeratin_plot_align, cytokeratin_plot,
  ncol = 3,
  guides = "collect"
) &
  ggplot2::theme(
    legend.position = "top"
  )) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram.svg"),
    width = 200,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram.pdf"),
    width = 200,
    height = 140
  ) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram.tif"),
    width = 200,
    height = 140,
    dpi = 300
  )

(patchwork::wrap_plots(
  ki67_p0, cytokeratin_p0,
  ncol = 1,
  guides = "collect"
) &
  ggplot2::theme(
    legend.position = "top"
  )) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram_full_range.svg"),
    width = 170,
    height = 135
  ) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram_full_range.pdf"),
    width = 170,
    height = 135
  ) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram_full_range.tif"),
    width = 170,
    height = 135,
    dpi = 300
  ) |> 
  save_plot(
    stringr::str_glue("{file_path_save}ki67_cytokeratin_histogram_full_range.png"),
    width = 170,
    height = 135,
    dpi = 300
  )

# For notification and reward
beepr::beep(sound = 8)