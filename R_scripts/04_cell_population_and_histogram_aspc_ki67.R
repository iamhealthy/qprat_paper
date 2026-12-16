library(tidyplots)

# Collect file names
file_path <- "aspc_ki67/04_qpproj_tissue_cellDetection_ki67AndCytokeratinThreshold_stromaThreshold/08_detectionsSignedDistance/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = "[.]csv$"
)

file_names

# Read into a df
df <- file_names |> 
  purrr::map(
    .f = \(x) {
      readr::read_csv(x, show_col_types = FALSE)
    },
    .progress = TRUE
  ) |> 
  purrr::list_rbind()

# Cell populations ####

df |> 
  dplyr::distinct(Classification) # four cell populations

df |> 
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 19,
      end = 20
    )
  ) |>
  tidyplot(x = Classification, color = Classification) |> 
  add_count_bar() |> 
  add_count_value(scale_cut = scales::cut_short_scale()) |>   
  theme_ggplot2() |> 
  adjust_x_axis(rotate_labels = TRUE) |> 
  adjust_y_axis_title(title = "Cell number") |> 
  remove_x_axis_labels() |> 
  remove_x_axis_title() |> 
  remove_x_axis_ticks() |> 
  adjust_legend_position(position = "top") |> 
  adjust_colors(
    guide = ggplot2::guide_legend(ncol = 2)
  ) |>
  split_plot(by = Image, scales = "fixed") |> 
  adjust_theme_details(
    panel.spacing = ggplot2::unit(5, "mm")
  ) |> 
  save_plot(stringr::str_glue("{file_path}01_cellPopulations.pdf")) |> 
  save_plot(stringr::str_glue("{file_path}01_cellPopulations.svg")) |> 
  save_plot(stringr::str_glue("{file_path}01_cellPopulations.tif", dpi = 300)) |> 
  save_plot(stringr::str_glue("{file_path}01_cellPopulations.png", dpi = 300))

# Histgram_ki67+ ####

# do not care if cytokeratin is + or -
base <- df |> 
  dplyr::filter(
    stringr::str_detect(Classification, stringr::fixed("ki67+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 19,
    end = 20)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    color = "#bbbbbb"
  ) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm")

base |> 
  save_plot(stringr::str_glue("{file_path}02_ki67Pos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}02_ki67PosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}02_ki67PosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}02_ki67PosSplitXAxisTrimmed.pdf"))

# Histgram_ki67- ####

# do not care if cytokeratin is + or -
base <- df |> 
  dplyr::filter(
    stringr::str_detect(Classification, stringr::fixed("ki67-"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 19,
    end = 20)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    color = "#bbbbbb"
  ) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm")

base |> 
  save_plot(stringr::str_glue("{file_path}02_ki67Neg.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}02_ki67NegXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}02_ki67NegSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}02_ki67NegSplitXAxisTrimmed.pdf"))

# Histogram_ki67+ cytokeratin+ ####
base <- df |> 
  dplyr::filter(
    stringr::str_detect(Classification, stringr::fixed("ki67+ cytokeratin+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 19,
    end = 20)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    color = "#bbbbbb"
  ) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm")

base |> 
  save_plot(stringr::str_glue("{file_path}03_ki67PosCytokeratinPos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}03_ki67PosCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}03_ki67PosCytokeratinPosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}03_ki67PosCytokeratinPosSplitXAxisTrimmed.pdf"))

# Histogram_ki67- cytokeratin+ ####
base <- df |> 
  dplyr::filter(
    stringr::str_detect(Classification, stringr::fixed("ki67- cytokeratin+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 19,
    end = 20)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    color = "#bbbbbb"
  ) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Count") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm")

base |> 
  save_plot(stringr::str_glue("{file_path}03_ki67NegCytokeratinPos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}03_ki67NegCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}03_ki67NegCytokeratinPosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}03_ki67NegCytokeratinPosSplitXAxisTrimmed.pdf"))

# For notification and reward
beepr::beep(sound = 8)