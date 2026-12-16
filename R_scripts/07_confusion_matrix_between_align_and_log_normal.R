library(tidyplots)

# Read align data ####
file_path_align <- "aspc_pndrg1/04_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThreshold_stromaThreshold/08_detectionsSignedDistance/"

file_names_align <- fs::dir_ls(
  path = file_path_align,
  type = "file",
  regexp = "[.]csv$"
)

file_names_align

# Image #5 is out of focus at the left part, so delete this one
file_names_align <- file_names_align[1:4]
file_names_align

file_names_align |> basename()

df_align <- file_names_align |> 
  purrr::map(
    .f = \(x) {
      readr::read_csv(x, show_col_types = FALSE)
    },
    .progress = TRUE
  ) |> 
  purrr::list_rbind()

# Read log normal data ####
file_path_lognormal <- "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/10_detectionsSignedDistanceLogNormal/"

file_names_lognormal <- fs::dir_ls(
  path = file_path_lognormal,
  type = "file",
  regexp = "[.]csv$"
)

# Image #5 is out of focus at the left part, so delete this one
file_names_lognormal <- file_names_lognormal[1:4]
file_names_lognormal

df_lognormal <- file_names_lognormal |> 
  purrr::map(
    .f = \(x) {
      readr::read_csv(x, show_col_types = FALSE)
    },
    .progress = TRUE
  ) |> 
  purrr::list_rbind()

# Join columns between df_algn and df_lognormal ####

# Some checks (should have same number of rows)
df_align |> dplyr::distinct(`Object ID`) |> dim()
df_align |> dim()

df_lognormal |> dplyr::distinct(`Object ID`) |> dim()
df_lognormal |> dim()

df <- dplyr::left_join(
  x = df_align,
  y = df_lognormal |> 
    dplyr::select(Image, `Object ID`, Classification),
  by = "Object ID",
  suffix = c("_align", "_lognormal")
)

df |> dim() # row number keeps the same
df |> names()

# Confusion matrix of all four cell populations ####

df <- df |> 
  dplyr::mutate(
    Classification_align = factor(Classification_align),
    Classification_lognormal = factor(Classification_lognormal)
  )

imgs <- df |> 
  dplyr::distinct(Image_align) |> 
  dplyr::pull()
imgs

confusion_mats <- imgs |> 
  purrr::map(
    .f = \(x) {
      # accuracy
      df |> 
        dplyr::filter(
          Image_align == x
        ) |> 
        yardstick::accuracy(
          truth = Classification_lognormal,
          estimate = Classification_align
        ) -> acs
      
      # confusion matrix
      df |> 
        dplyr::filter(
          Image_align == x
        ) |>  
        yardstick::conf_mat(
          truth = Classification_lognormal,
          estimate = Classification_align,
          dnn = c("ALPHaT", "Lognormal")
        ) -> cm
      
      # as tibble
      img <- stringr::str_sub(x, start = 1, end = 10)
      acs_percent <- paste0(
        round(acs$.estimate * 100, digits = 2),
        "%"
      )
      
      cm$table |> 
        tibble::as_tibble() |>
        dplyr::mutate(
          img_acs = paste0(img, ": ", acs_percent)
        ) -> cm_tibble

      return(cm_tibble)
    }
  ) |> 
  purrr::list_rbind()
confusion_mats

file_path_save <- "aspc_pndrg1/more_plots_confusion_matrix/"

# Plot
confusion_mats |> 
  tidyplot(x = ALPHaT, y = Lognormal, color = n, dodge_width = 0) |> 
  add_heatmap() |> 
  add_data_labels(
    label = n, 
    color = "#000000", 
    label_position = "center",
    fontsize = 9,
    fontface = "bold"
  ) |> 
  remove_clipping() |> 
  remove_legend_title() |>
  remove_x_axis_ticks() |> 
  remove_y_axis_ticks() |> 
  adjust_x_axis(rotate_labels = TRUE) |> 
  adjust_padding(all = 0) |> 
  adjust_colors(new_colors = c("#ffffff", "#775500")) |> 
  reorder_x_axis_levels(
    "pNDRG1+ cytokeratin+",
    "pNDRG1- cytokeratin+",
    "pNDRG1+ cytokeratin-",
    "pNDRG1- cytokeratin-",
  ) |> 
  reorder_y_axis_levels(
    "pNDRG1- cytokeratin-",
    "pNDRG1+ cytokeratin-",
    "pNDRG1- cytokeratin+",
    "pNDRG1+ cytokeratin+"
  ) |> 
  adjust_theme_details(
    legend.key.height = ggplot2::unit(1, "null")
  ) |> 
  split_plot(by = img_acs) |> 
  adjust_theme_details(
    panel.spacing = ggplot2::unit(5, "mm")
  ) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal_full.pdf")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal_full.svg")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal_full.png")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal_full.tif"))

# Confusion matrix of two cell populations (cytokeratin+) ####
df <- df |> 
  dplyr::filter(
    stringr::str_detect(Classification_align, stringr::fixed("cytokeratin+"))
  ) |> 
  dplyr::filter(
    stringr::str_detect(Classification_lognormal, stringr::fixed("cytokeratin+"))
  ) |> 
  dplyr::mutate(
    Classification_align = factor(Classification_align),
    Classification_lognormal = factor(Classification_lognormal)
  )

confusion_mats <- imgs |> 
  purrr::map(
    .f = \(x) {
      # accuracy
      df |> 
        dplyr::filter(
          Image_align == x
        ) |> 
        yardstick::accuracy(
          truth = Classification_lognormal,
          estimate = Classification_align
        ) -> acs
      
      # confusion matrix
      df |> 
        dplyr::filter(
          Image_align == x
        ) |>  
        yardstick::conf_mat(
          truth = Classification_lognormal,
          estimate = Classification_align,
          dnn = c("ALPHaT", "Lognormal")
        ) -> cm
      
      # as tibble
      img <- stringr::str_sub(x, start = 1, end = 10)
      acs_percent <- paste0(
        round(acs$.estimate * 100, digits = 2),
        "%"
      )
      
      cm$table |> 
        tibble::as_tibble() |>
        dplyr::mutate(
          img_acs = paste0(img, ": ", acs_percent)
        ) -> cm_tibble

      return(cm_tibble)
    }
  ) |> 
  purrr::list_rbind()
confusion_mats

# Plot
confusion_mats |> 
  tidyplot(x = ALPHaT, y = Lognormal, color = n, dodge_width = 0) |> 
  add_heatmap() |> 
  add_data_labels(
    label = n, 
    color = "#000000", 
    label_position = "center",
    fontsize = 9,
    fontface = "bold"
  ) |> 
  remove_clipping() |> 
  remove_legend_title() |>
  remove_x_axis_ticks() |> 
  remove_y_axis_ticks() |> 
  adjust_x_axis(rotate_labels = TRUE) |> 
  adjust_padding(all = 0) |> 
  adjust_colors(new_colors = c("#ffffff", "#775500")) |> 
  reorder_x_axis_levels(
    "pNDRG1+ cytokeratin+",
    "pNDRG1- cytokeratin+"
  ) |> 
  reorder_y_axis_levels(
    "pNDRG1- cytokeratin+",
    "pNDRG1+ cytokeratin+"
  ) |> 
  adjust_theme_details(
    legend.key.height = ggplot2::unit(1, "null")
  ) |> 
  split_plot(by = img_acs) |> 
  adjust_theme_details(
    panel.spacing = ggplot2::unit(5, "mm")
  ) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal.pdf")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal.svg")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal.png")) |> 
  save_plot(stringr::str_glue("{file_path_save}confusion_matrix_between_align_and_lognormal.tif"))

# For notification and reward
beepr::beep(sound = 8)