library(tidyplots)

#install.packages("pak")
#pak::pak("iamhealthy/qprat")
library(qprat)

# Gaussian blur sigma = 5, 10, 15, or 20

sigma <- 5

# Collect file names
file_path <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/06_textImage/"

file_names <- fs::dir_ls(
  path = file_path,
  type = "file",
  regexp = paste0("Sigma", sigma, "[.]csv$")
)

file_names

# Image #5 is out of focus at the left part, so delete this one
file_names <- file_names[1:4]
file_names

# Read into a df
df <- file_names |>
  purrr::map(
    .f = \(x) {
      px_value <- readr::read_csv(x, show_col_types = FALSE, col_names = FALSE) |>
        as.matrix() |>
        as.numeric()

      df_px <- tibble::tibble(
        Image = basename(x),
        pixel_value = px_value
      )

      return(df_px)
    },
    .progress = TRUE
  ) |>
  purrr::list_rbind() |>
  dplyr::filter(pixel_value != 0) |> # remove pixel value being 0
  dplyr::mutate(
    # factor levels by first appearance
    Image = forcats::fct_inorder(Image)
  )

image_names <- df |>
  dplyr::pull(Image) |>
  levels()

image_names

# Find the thresholds of stroma

# Let plot fill plot pane
# tidyplots_options(width = NA, height = NA)

# Back to default (i.e. absolute dimensions in 50 mm * 50 mm)
tidyplots_options()

# Bird-view of histograms
bin_width <- 5 # tailored
column_name <- "pixel_value"

p0 <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_legend_position(position = "top") |>
  adjust_size(width = 150) |>
  adjust_x_axis_title(title = "Pixel value") |>
  adjust_y_axis_title(title = "Count")
p0

# Zoom in (i.e. setting x axis limits)
first_peak_left <- 0
first_peak_right <- 5000

plot <- df |>
  dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
  tidyplot(x = !!rlang::sym(column_name), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |>
  adjust_x_axis_title(title = "Pixel value") |>
  adjust_y_axis_title(title = "Count")
plot

# Generate a new df with aligned histogram

# The image to which others will be aligned
ref_image <- ref_image <- image_names[image_names |> stringr::str_detect(pattern = "#1")]

df_align <- df |>
  qprat::hist_align_df(
    column_name = !!rlang::sym(column_name),
    first_peak_left = first_peak_left,
    first_peak_right = first_peak_right,
    bin_width = bin_width,
    bin_proportion = 0.05, # tailored
    ref_image = ref_image
  )

df_align |> names()
# Two new columns added:
# mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
# column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

plot_align <- df_align |>
  dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |>
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |>
  adjust_x_axis_title(title = "Pixel value (alignment)") |>
  adjust_y_axis_title(title = "Count")
plot_align

file_path_save <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/06_textImageThreshold/"
if (!fs::dir_exists(file_path_save)) {
  fs::dir_create(file_path_save)
}

(patchwork::wrap_plots(
  plot, plot_align, plot,
  ncol = 3,
  guides = "collect"
) &
  ggplot2::theme(
    legend.position = "top"
  )) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.svg"),
    width = 200
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.pdf"),
    width = 200
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.tif"),
    width = 200,
    dpi = 300
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.png"),
    width = 200,
    dpi = 300
  )

p0 |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.svg")
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.pdf")
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.tif"),
    dpi = 300
  ) |>
  save_plot(
    stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.png"),
    dpi = 300
  )

# Threshold propagation
ref_image_thresholds <- c(2500, 3000, 3500, 4000, 4500) # empirically determined

thresholds <- ref_image_thresholds |>
  purrr::map(
    .f = \(x) {
      df_align_threshold <- df_align |>
        qprat::hist_threshold_propagate_df(
          column_name = !!rlang::sym(column_name),
          ref_image_threshold = x
        )

      df_align_threshold <- df_align_threshold |>
        dplyr::mutate(
          ref_image_threshold = x
        )

      return(df_align_threshold)
    }
  ) |>
  purrr::list_rbind()

thresholds |>
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |>
  readr::write_tsv(
    stringr::str_glue("{file_path_save}df_align_fibronectin_sigma{sigma}.txt")
  )

thresholds |>
  dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |>
  writexl::write_xlsx(
    stringr::str_glue("{file_path_save}df_align_fibronectin_sigma{sigma}.xlsx")
  )

sigmas <- c(10, 15, 20)

purrr::map(
  .x = sigmas,
  .f = \(x) {
    sigma <- x
    # Collect file names
    file_path <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/06_textImage/"

    file_names <- fs::dir_ls(
      path = file_path,
      type = "file",
      regexp = paste0("Sigma", sigma, "[.]csv$")
    )

    file_names

    # Image #5 is out of focus at the left part, so delete this one
    file_names <- file_names[1:4]
    file_names

    # Read into a df
    df <- file_names |>
      purrr::map(
        .f = \(x) {
          px_value <- readr::read_csv(x, show_col_types = FALSE, col_names = FALSE) |>
            as.matrix() |>
            as.numeric()

          df_px <- tibble::tibble(
            Image = basename(x),
            pixel_value = px_value
          )

          return(df_px)
        },
        .progress = TRUE
      ) |>
      purrr::list_rbind() |>
      dplyr::filter(pixel_value != 0) |> # remove pixel value being 0
      dplyr::mutate(
        # factor levels by first appearance
        Image = forcats::fct_inorder(Image)
      )

    image_names <- df |>
      dplyr::pull(Image) |>
      levels()

    image_names

    # Find the thresholds of stroma

    # Let plot fill plot pane
    # tidyplots_options(width = NA, height = NA)

    # Back to default (i.e. absolute dimensions in 50 mm * 50 mm)
    tidyplots_options()

    # Bird-view of histograms
    bin_width <- 5 # tailored
    column_name <- "pixel_value"

    p0 <- df |>
      dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
      tidyplot(x = !!rlang::sym(column_name), color = Image) |>
      add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
      add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
      adjust_legend_position(position = "top") |>
      adjust_size(width = 150) |>
      adjust_x_axis_title(title = "Pixel value") |>
      adjust_y_axis_title(title = "Count")
    p0

    # Zoom in (i.e. setting x axis limits)
    first_peak_left <- 0
    first_peak_right <- 5000

    plot <- df |>
      dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
      tidyplot(x = !!rlang::sym(column_name), color = Image) |>
      add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
      add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
      adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |>
      adjust_x_axis_title(title = "Pixel value") |>
      adjust_y_axis_title(title = "Count")
    plot

    # Generate a new df with aligned histogram

    # The image to which others will be aligned
    ref_image <- ref_image <- image_names[image_names |> stringr::str_detect(pattern = "#1")]

    df_align <- df |>
      qprat::hist_align_df(
        column_name = !!rlang::sym(column_name),
        first_peak_left = first_peak_left,
        first_peak_right = first_peak_right,
        bin_width = bin_width,
        bin_proportion = 0.05, # tailored
        ref_image = ref_image
      )

    df_align |> names()
    # Two new columns added:
    # mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
    # column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

    plot_align <- df_align |>
      dplyr::mutate(Image = stringr::str_sub(Image, 9, 10)) |>
      tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |>
      add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |>
      add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
      adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |>
      adjust_x_axis_title(title = "Pixel value (alignment)") |>
      adjust_y_axis_title(title = "Count")
    plot_align

    file_path_save <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/06_textImageThreshold/"
    if (!fs::dir_exists(file_path_save)) {
      fs::dir_create(file_path_save)
    }

    (patchwork::wrap_plots(
      plot, plot_align, plot,
      ncol = 3,
      guides = "collect"
    ) &
      ggplot2::theme(
        legend.position = "top"
      )) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.svg"),
        width = 200
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.pdf"),
        width = 200
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.tif"),
        width = 200,
        dpi = 300
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}.png"),
        width = 200,
        dpi = 300
      )

    p0 |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.svg")
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.pdf")
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.tif"),
        dpi = 300
      ) |>
      save_plot(
        stringr::str_glue("{file_path_save}fibronectin_histogram_sigma{sigma}_full_range.png"),
        dpi = 300
      )

    # Threshold propagation
    ref_image_thresholds <- c(2500, 3000, 3500, 4000, 4500) # empirically determined

    thresholds <- ref_image_thresholds |>
      purrr::map(
        .f = \(x) {
          df_align_threshold <- df_align |>
            qprat::hist_threshold_propagate_df(
              column_name = !!rlang::sym(column_name),
              ref_image_threshold = x
            )

          df_align_threshold <- df_align_threshold |>
            dplyr::mutate(
              ref_image_threshold = x
            )

          return(df_align_threshold)
        }
      ) |>
      purrr::list_rbind()

    thresholds |>
      dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |>
      readr::write_tsv(
        stringr::str_glue("{file_path_save}df_align_fibronectin_sigma{sigma}.txt")
      )

    thresholds |>
      dplyr::rename(threshold = rlang::sym(paste0(column_name, "_threshold"))) |>
      writexl::write_xlsx(
        stringr::str_glue("{file_path_save}df_align_fibronectin_sigma{sigma}.xlsx")
      )
  }
)

# For notification and reward
beepr::beep(sound = 8)