library(tidyplots)

# Collect file names
file_path <- "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/10_detectionsSignedDistanceLogNormal/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = "[.]csv$"
)

file_names

# Image #5 is out of focus at the left part, so delete this one
file_names <- file_names[1:4]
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
        Classification == "pNDRG1+ cytokeratin+"
      ) |>
      dplyr::mutate(
        pndrg1_tag = ifelse(
          test = (`Cell: pNDRG1: Max` >= quantile(`Cell: pNDRG1: Max`, probs = qtil)),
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
        Classification == "pNDRG1+ cytokeratin-"
      ) |>
      dplyr::mutate(
        pndrg1_tag = ifelse(
          test = (`Cell: pNDRG1: Max` >= quantile(`Cell: pNDRG1: Max`, probs = qtil)),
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
        Classification == "pNDRG1- cytokeratin-"
      ) |>
      dplyr::mutate(
        pndrg1_tag = ifelse(
          test = (`Cell: pNDRG1: Max` < quantile(`Cell: pNDRG1: Max`, probs = (1 - qtil))),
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
        Classification == "pNDRG1- cytokeratin+"
      ) |>
      dplyr::mutate(
        pndrg1_tag = ifelse(
          test = (`Cell: pNDRG1: Max` < quantile(`Cell: pNDRG1: Max`, probs = (1 - qtil))),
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
      dplyr::filter(pndrg1_tag == 1) |>
      dplyr::filter(cytokeratin_tag == 1)

    # Histgram_pNDRG1+ vs pNDRG1- ####

    # do not care if cytokeratin is + or -

    base <- df_all |>
      dplyr::mutate(
        Classification_1 = ifelse(
          test = stringr::str_detect(Classification, stringr::fixed("pNDRG1+")),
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
      save_plot(stringr::str_glue("{file_path}04_pNDRG1PosVsNeg{qtil * 100}.pdf")) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}04_pNDRG1PosVsNegXAxisTrimmed{qtil * 100}.pdf"))

    base |>
      split_plot(by = Image, scales = "fixed") |>
      save_plot(stringr::str_glue("{file_path}04_pNDRG1PosVsNegSplit{qtil * 100}.pdf")) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}04_pNDRG1PosVsNegSplitXAxisTrimmed{qtil * 100}.pdf"))

    # Histogram_pNDRG1+ cytokeratin+ vs. pNDRG1- cytokeratin+ ####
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
          start = 9,
          end = 10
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
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPos{qtil * 100}.pdf"), width = 100) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosXAxisTrimmed{qtil * 100}.pdf"))

    base |>
      split_plot(by = Image, scales = "fixed") |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit{qtil * 100}.svg")) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit{qtil * 100}.pdf")) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit{qtil * 100}.tif"), dpi = 300) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplit{qtil * 100}.png"), dpi = 300) |>
      adjust_x_axis(limits = c(-300, 300)) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.svg")) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.pdf")) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.tif"), dpi = 300) |>
      save_plot(stringr::str_glue("{file_path}05_pNDRG1PosVsNegCytokeratinPosSplitXAxisTrimmed{qtil * 100}.png"), dpi = 300)
  }
)

# For notification and reward
beepr::beep(sound = 8)
