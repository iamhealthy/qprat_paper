library(tidyplots)

file_path <- "D:/8_tak/30_QuPath-study_2025-07-27/19_Front-Bioinfom_2025_spacial_tromal_2025-12-06/AsPC_NDRG1/results/thresholds/20250328_spatial_full/all_measurements.csv"

df <- file_path |> 
  readr::read_csv(show_col_types = FALSE)

# Image #5 is out of focus at the left part, so delete this one

df |> 
  dplyr::distinct(Image)

df <- df |> 
  dplyr::filter(
    !stringr::str_detect(
      string = Image,
      pattern = stringr::fixed("#5")
    )
  )

df |> 
  dplyr::distinct(Image)

# Cell populations ####

df |> 
  dplyr::distinct(Classification) # four cell populations

# Histogram_pNDRG1+ vs pNDRG1- ####

# do not care if cytokeratin is + or -
base <- df |> 
  dplyr::mutate(
    Classification = ifelse(
      test = is.na(Classification),
      yes = "NEG",
      no = Classification
    )
  ) |> 
  dplyr::mutate(
    Classification_1 = ifelse(
      test = stringr::str_detect(Classification, "pNDRG1"),
      yes = "pNDRG1+",
      no = "pNDRG1-"
    )
  ) |> 
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 9,
      end = 10
    )
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`,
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

file_path_save <- "aspc_pndrg1/more_plots_fbioinfo_raw/"

if (!fs::dir_exists(file_path_save)) {
  file_path_save |> fs::dir_create()
}

base |> 
  save_plot(stringr::str_glue("{file_path_save}04_pNDRG1PosVsNeg_fbioinfo_raw.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}04_pNDRG1PosVsNegSplitXAxisTrimmed_fbioinfo_raw.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}04_pNDRG1PosVsNegSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}04_pNDRG1PosVsNegSplitXAxisTrimmed.pdf"))

# Histogram_pNDRG1+ cytokeratin+ vs. pNDRG1- cytokeratin+ ####
base <- df |> 
  dplyr::mutate(
    Classification = ifelse(
      test = is.na(Classification),
      yes = "pNDRG1- cytokeratin-",
      no = Classification
    )
  ) |> 
  dplyr::mutate(
    Classification_1 = dplyr::case_when(
      Classification == "FITC KER: CY5 pNDRG1" ~ "pNDRG1+ cytokeratin+",
      Classification == "FITC KER" ~ "pNDRG1- cytokeratin+",
      Classification == "CY5 pNDRG1" ~ "pNDRG1+ cytokeratin-",
      .default = Classification
    )
  ) |> 
  dplyr::filter(
    stringr::str_detect(
      string = Classification_1,
      pattern = stringr::fixed("cytokeratin+")
    )
  ) |> 
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 9,
      end = 10
    )
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`,
    color = Classification_1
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
  save_plot(stringr::str_glue("{file_path_save}05_pNDRG1PosVsNegCytokeratinPos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}05_pNDRG1PosVsNegCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit.svg")) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit.pdf")) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit.tif"), dpi = 300) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit.png"), dpi = 300) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed.svg")) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed.pdf")) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed.tif"), dpi = 300) |> 
  save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed.png"), dpi = 300)

# For notification
beepr::beep(sound = 8)