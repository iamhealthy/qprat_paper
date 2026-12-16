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

# Histgram_ki67+ vs ki67- ####

# do not care if cytokeratin is + or -

base <- df |>
  dplyr::mutate(
    Classification_1 = ifelse(
      test = stringr::str_detect(Classification, stringr::fixed("ki67+")),
      yes = "ki67+",
      no = "ki67-"
    )
  ) |> 
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 19,
      end = 20
    )
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`,
    color = Classification_1
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    mapping = ggplot2::aes(y = ggplot2::after_stat(density)),
    position = "identity",
    alpha = 0.2
  ) |> 
  add(
    ggplot2::geom_freqpoly(
      binwidth = 20,
      boundary = 0,
      mapping = ggplot2::aes(y = ggplot2::after_stat(density))
    )
  ) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Probability") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm") |> 
  adjust_legend_title(title = "Classification") |> 
  adjust_legend_position(position = "top")

base |> 
  save_plot(stringr::str_glue("{file_path}04_ki67PosVsNeg.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegSplitXAxisTrimmed.pdf"))

# Histogram_ki67+ cytokeratin+ vs. ki67- cytokeratin+ ####
base <- df |>
  dplyr::filter(
    stringr::str_detect(
      string = Classification, 
      pattern = stringr::fixed("cytokeratin+")
    )
  ) |> 
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 19,
      end = 20
    )
  ) |> 
  tidyplot(
    x = `Signed distance to annotation with stroma+ µm`,
    color = Classification
  ) |> 
  add_histogram(
    binwidth = 20, 
    boundary = 0,
    mapping = ggplot2::aes(y = ggplot2::after_stat(density)),
    position = "identity",
    alpha = 0.2
  ) |> 
  add(ggplot2::geom_freqpoly(
    binwidth = 20,
    boundary = 0,
    mapping = ggplot2::aes(y = ggplot2::after_stat(density))
  )) |> 
  add_reference_lines(x = 0) |>   
  adjust_y_axis_title(title = "Probability") |> 
  adjust_x_axis_title(title = "Signed distance to stromal border, µm") |> 
  adjust_legend_position(position = "top")
base

base |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPos.pdf"), width = 100) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit.svg")) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit.pdf")) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit.tif"), dpi = 300) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit.png"), dpi = 300) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed.svg")) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed.pdf")) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed.tif"), dpi = 300) |> 
  save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed.png"), dpi = 300)

# For notification and reward
beepr::beep(sound = 8)