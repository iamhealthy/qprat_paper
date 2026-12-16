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

qtils <- c(0, 0.25, 0.5) # quantiles

purrr::walk(
  .x = qtils,
  .f = \(qtil) {
    df_sub1 <- df |>
      dplyr::filter(
        Classification == "ki67+ cytokeratin+"
      ) |>
      dplyr::mutate(
        ki67_tag = ifelse(
          test = (`Nucleus: Ki67: Max` >= quantile(`Nucleus: Ki67: Max`, probs = qtil)),
          yes = 1,
          no = 0
        ),
        cytokeratin_tag = ifelse(
          test = (`Cytoplasm: cytokeratin: Median` > quantile(`Cytoplasm: cytokeratin: Median`, probs = qtil)),
          yes = 1,
          no = 0
        ),
        .by = c(Image, Classification)
      )

    df_sub2 <- df |>
      dplyr::filter(
        Classification == "ki67+ cytokeratin-"
      ) |>
      dplyr::mutate(
        ki67_tag = ifelse(
          test = (`Nucleus: Ki67: Max` >= quantile(`Nucleus: Ki67: Max`, probs = qtil)),
          yes = 1,
          no = 0
        ),
        cytokeratin_tag = ifelse(
          test = (`Cytoplasm: cytokeratin: Median` <= quantile(`Cytoplasm: cytokeratin: Median`, probs = (1 - qtil))),
          yes = 1,
          no = 0
        ),
        .by = c(Image, Classification)
      )

    df_sub3 <- df |>
      dplyr::filter(
        Classification == "ki67- cytokeratin-"
      ) |>
      dplyr::mutate(
        ki67_tag = ifelse(
          test = (`Nucleus: Ki67: Max` < quantile(`Nucleus: Ki67: Max`, probs = (1 - qtil))),
          yes = 1,
          no = 0
        ),
        cytokeratin_tag = ifelse(
          test = (`Cytoplasm: cytokeratin: Median` <= quantile(`Cytoplasm: cytokeratin: Median`, probs = (1 - qtil))),
          yes = 1,
          no = 0
        ),
        .by = c(Image, Classification)
      )

    df_sub4 <- df |>
      dplyr::filter(
        Classification == "ki67- cytokeratin+"
      ) |>
      dplyr::mutate(
        ki67_tag = ifelse(
          test = (`Nucleus: Ki67: Max` < quantile(`Nucleus: Ki67: Max`, probs = (1 - qtil))),
          yes = 1,
          no = 0
        ),
        cytokeratin_tag = ifelse(
          test = (`Cytoplasm: cytokeratin: Median` > quantile(`Cytoplasm: cytokeratin: Median`, probs = qtil)),
          yes = 1,
          no = 0
        ),
        .by = c(Image, Classification)
      )

    df_all <- dplyr::bind_rows(df_sub1, df_sub2, df_sub3, df_sub4) |>
      dplyr::filter(ki67_tag == 1) |>
      dplyr::filter(cytokeratin_tag == 1)

    # Histgram_ki67+ vs ki67- ####

    # do not care if cytokeratin is + or -

    base <- df_all |>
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
      save_plot(stringr::str_glue("{file_path}04_ki67PosVsNeg{qtil * 100}.pdf")) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegXAxisTrimmed{qtil * 100}.pdf"))

    base |>
      split_plot(by = Image, scales = "fixed") |>
      save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegSplit{qtil * 100}.pdf")) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}04_ki67PosVsNegSplitXAxisTrimmed{qtil * 100}.pdf"))

    # Histogram_ki67+ cytokeratin+ vs. ki67- cytokeratin+ ####
    base <- df_all |>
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
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPos{qtil * 100}.pdf"), width = 100) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosXAxisTrimmed{qtil * 100}.pdf"))

    base |>
      split_plot(by = Image, scales = "fixed") |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit{qtil * 100}.svg")) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit{qtil * 100}.pdf")) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit{qtil * 100}.tif"), dpi = 300) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplit{qtil * 100}.png"), dpi = 300) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.svg")) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.pdf")) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.tif"), dpi = 300) |>
      save_plot(stringr::str_glue("{file_path}05_ki67PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.png"), dpi = 300)
  }
)

# For notification and reward
beepr::beep(sound = 8)