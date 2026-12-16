# Read a json template of pixel classifier (fibronectin/stroma)
json_file <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/classifiers/pixel_classifiers/02_img1FibronectinSigma5Threshold4622Template.json"
json_template <- jsonlite::read_json(path = json_file)

# Collect file names
file_names <- fs::dir_ls(
  path = "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/06_textImageThreshold/",
  type = "file",
  regexp = "[.]txt$"
)

file_names

# Reorder the element
file_names <- file_names[c(4, 1:3)]
file_names

# Read the contents of file_names into a df 
df_norm_thresh <- purrr::map2(
  .x = file_names,
  .y = c(5, 10, 15, 20), # sigma values
  .f = \(x, y) {
    df = readr::read_tsv(x, show_col_types = FALSE)

    df <- df |> 
      dplyr::mutate(
        sigma_value = y
      )
    
    return(df)
  }
) |> 
  purrr::list_rbind()

df_norm_thresh

# Create all possible pixel classifiers (json files)

purrr::walk2(
  .x = c(paste0("#", 1:5)), # specify each image
  .y = c(1:5),
  .f = \(x, y) {
    img_subset <- df_norm_thresh |> 
      dplyr::select(Image, threshold, sigma_value) |> 
      dplyr::filter(grepl(x, Image)) |> 
      dplyr::mutate(Image = paste0("img", y))
    
    img_names <- img_subset |> dplyr::pull(Image)
    sigmas <- img_subset |> dplyr::pull(sigma_value)
    thresholds <- img_subset |> dplyr::pull(threshold)

    purrr:::pwalk(
      .l = list(x = img_names, y = sigmas, z = thresholds),
      .f = \(x, y, z) {
        json_template$op$op$ops[[1]]$sigmaX = y
        json_template$op$op$ops[[1]]$sigmaY = y
        json_template$op$op$ops[[2]]$thresholds = list(z)

        json_directory <- "aspc_pndrg1/03_qpproj_tissue_stromaThreshold/classifiers/pixel_classifiers/"

        json_file_name = paste0(
          json_directory, "02_", x, 
          "Fibronectin", "Sigma", y, 
          "Threshold", z, ".json")

        jsonlite::write_json(
          json_template, 
          json_file_name, 
          pretty = TRUE, 
          auto_unbox = TRUE)})
  }
)

# For notification and reward
beepr::beep(sound = 8)