import sys, os
sys.path.append("aspc_pndrg1/Python_scripts/functions/")

from python import (
    load_and_preprocess_files,
    fitting_and_tabling
)

# ===========
# Some parameters
# ===========

# Define folder and file paths
folder_path = "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/04_detections/"

# Image #5 is out of focus at the left part, so delete this one
file_paths = [
    "AsPC LZ #1 GEM  Ker488 FN 568 pN 647 _01.vsi - 20x_detections.txt",
    "AsPC LZ #2 GEM  Ker488 FN 568 pN 647 _01.vsi - 20x_detections.txt",
    "AsPC LZ #3 GEM  Ker488 FN 568 pN 647 _01.vsi - 20x_detections.txt",
    "AsPC LZ #4 GEM  Ker488 FN 568 pN 647 _01.vsi - 20x_detections.txt",
    #"AsPC LZ #5 GEM  Ker488 FN 568 pN 647 _01.vsi - 20x_detections.txt",
]

# Expected column mappings
expected_columns = {
    "Class": ["Classification"],
    "DAPI": ["Nucleus: DAPI: Median"],
    "cytokeratin": ["Cytoplasm: cytokeratin: Median"],
    "pNDRG1": ["Cell: pNDRG1: Max"],
    "fibronectin": ["Cell: fibronectin: Median"]
}

# Define bin sizes for each channel
bin_sizes = {
    "DAPI": 150,
    "cytokeratin": 5,
    "pNDRG1": 5,
    "fibronectin": 20
}

# Load and preprocess data
dfs, column_mapping = load_and_preprocess_files(folder_path, file_paths, expected_columns)

# ==========
# pNDRG1: lognormalfitting, histograms/pdf/cdf table saving
# ==========

col_name = "pNDRG1"

result_table, lognorm_params_table = fitting_and_tabling(
    bin_sizes, 
    dfs, 
    column_mapping, 
    col_name
)

folder_path = "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/09_detectionsThresholdLogNormal/"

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
