import sys, os
sys.path.append("aspc_ki67/Python_scripts/functions/")

from python import (
    load_and_preprocess_files,
    fitting_and_tabling
)

# ===========
# Some parameters
# ===========

# Define folder and file paths
folder_path = "aspc_ki67/05_qpproj_tissue_cellDetection_ki67AndCytokeratinThresholdUsingLogNormal/04_detections/"

# Image #4 is out of focus at the left part, so delete this one
file_paths = [
    "Image_AsPC LZ GEM #1 Ker488 FN568 Ki67 647 yH800.vsi - 20x_DAPI_ FITC_ TRITC_ CY5_01_detections.txt",
    "Image_AsPC LZ GEM #2 Ker488 FN568 Ki67 647 yH800.vsi - 20x_DAPI_ FITC_ TRITC_ CY5_01_detections.txt",
    "Image_AsPC LZ GEM #3 Ker488 FN568 Ki67 647 yH800.vsi - 20x_DAPI_ FITC_ TRITC_ CY5_01_detections.txt",
    #"Image_AsPC LZ GEM #4 Ker488 FN568 Ki67 647 yH800.vsi - 20x_DAPI_ FITC_ TRITC_ CY5_01_detections.txt",
    "Image_AsPC LZ GEM #5 Ker488 FN568 Ki67 647 yH800.vsi - 20x_DAPI_ FITC_ TRITC_ CY5_01_detections.txt",
]

# Expected column mappings
expected_columns = {
    "Class": ["Classification"],
    "DAPI": ["Nucleus: DAPI: Median"],
    "cytokeratin": ["Cytoplasm: cytokeratin: Median"],
    "ki67": ["Nucleus: Ki67: Max"],
    "fibronectin": ["Cell: fibronectin: Median"]
}

# Define bin sizes for each channel
bin_sizes = {
    "DAPI": 150,
    "cytokeratin": 30,
    "ki67": 5,
    "fibronectin": 20
}

# Load and preprocess data
dfs, column_mapping = load_and_preprocess_files(folder_path, file_paths, expected_columns)

# ==========
# ki67: lognormalfitting, histograms/pdf/cdf table saving
# ==========

col_name = "ki67"

result_table, lognorm_params_table = fitting_and_tabling(
    bin_sizes, 
    dfs, 
    column_mapping, 
    col_name
)

folder_path = "aspc_ki67/05_qpproj_tissue_cellDetection_ki67AndCytokeratinThresholdUsingLogNormal/09_detectionsThresholdLogNormal/"

os.makedirs(
    f"{folder_path}",
    exist_ok = True
)

result_table.to_csv(
    f"{folder_path}/{col_name}_lognormal_results.txt",
    sep = "\t",
    index = False
)

result_table.to_excel(
    f"{folder_path}/{col_name}_lognormal_results.xlsx",
    index = False
)

lognorm_params_table.to_csv(
    f"{folder_path}/{col_name}_lognormal_params.txt",
    sep = "\t",
    index = False
)

lognorm_params_table.to_excel(
    f"{folder_path}/{col_name}_lognormal_params.xlsx",
    index = False
)

# ==========
# Cytokeratin: lognormal fitting, histograms/pdf/cdf table saving
# ==========

col_name = "cytokeratin"

result_table, lognorm_params_table = fitting_and_tabling(
    bin_sizes, 
    dfs, 
    column_mapping, 
    col_name
)

result_table.to_csv(
    f"{folder_path}/{col_name}_lognormal_results.txt",
    sep = "\t",
    index = False
)

result_table.to_excel(
    f"{folder_path}/{col_name}_lognormal_results.xlsx",
    index = False
)

lognorm_params_table.to_csv(
    f"{folder_path}/{col_name}_lognormal_params.txt",
    sep = "\t",
    index = False
)

lognorm_params_table.to_excel(
    f"{folder_path}/{col_name}_lognormal_params.xlsx",
    index = False
)
