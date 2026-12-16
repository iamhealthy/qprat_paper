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

file_path_save <- "aspc_pndrg1/more_plots_fbioinfo_raw/"

df |> 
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
  dplyr::mutate(
    Image = stringr::str_sub(
      string = Image,
      start = 9,
      end = 10
    )
  ) |> 
  tidyplot(x = Classification_1, color = Classification_1) |> 
  add_count_bar() |> 
  add_count_value(scale_cut = scales::cut_short_scale()) |> 
  adjust_x_axis(rotate_labels = TRUE) |> 
  adjust_y_axis_title(title = "Cell number") |> 
  remove_x_axis_labels() |> 
  remove_x_axis_title() |> 
  remove_x_axis_ticks() |> 
  adjust_legend_position(position = "top") |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}01_CellPopulations.pdf"))

# Histram_pNDRG1+ ####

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
  dplyr::filter(
    stringr::str_detect(Classification_1, stringr::fixed("pNDRG1+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 9,
    end = 10)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`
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
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1Pos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1PosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1PosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1PosSplitXAxisTrimmed.pdf"))

# Histogram_pNDRG1- ####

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
  dplyr::filter(
    stringr::str_detect(Classification_1, stringr::fixed("pNDRG1-"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 9,
    end = 10)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`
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
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1Neg.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1NegXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1NegSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}02_pNDRG1NegSplitXAxisTrimmed.pdf"))

# Histogram_pNDRG1+ cytokeratin+ ####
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
    stringr::str_detect(Classification_1, stringr::fixed("pNDRG1+ cytokeratin+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 9,
    end = 10)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`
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
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1PosCytokeratinPos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1PosCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1PosCytokeratinPosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}03_NDRG1PosCytokeratinPosSplitXAxisTrimmed.pdf"))

# Histogram_pNDRG1- cytokeratin+ ####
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
    stringr::str_detect(Classification_1, stringr::fixed("pNDRG1- cytokeratin+"))
  ) |> 
  dplyr::mutate(Image = stringr::str_sub(
    string = Image,
    start = 9,
    end = 10)
  ) |> 
  tidyplot(
    x = `Signed distance to annotation Stroma µm`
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
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1NegCytokeratinPos.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1NegCytokeratinPosXAxisTrimmed.pdf"))

base |> 
  split_plot(by = Image, scales = "fixed") |> 
  save_plot(stringr::str_glue("{file_path_save}03_pNDRG1NegCytokeratinPosSplit.pdf")) |> 
  adjust_x_axis(limits = c(-300, 300)) |> 
  save_plot(stringr::str_glue("{file_path_save}03_NDRG1NegCytokeratinPosSplitXAxisTrimmed.pdf"))

# For notification
beepr::beep(sound = 8)