import os
import pandas as pd
from pathlib import Path
import sys
sys.path.append("aspc_pndrg1/Python_scripts/functions/")

from python import (
    map_percentile_threshold
)

folder_path = "aspc_pndrg1/05_qpproj_tissue_cellDetection_pndrg1AndCytokeratinThresholdUsingLogNormal/09_detectionsThresholdLogNormal/"
end_with = "params.txt"

# List files ended with params.txt and store to list_files
file_names = [f for f in os.listdir(folder_path) if f.endswith(end_with)]

print(f"Number of files: {len(file_names)}")
print(f"List of files: {file_names}")

percentile_threshold = {
    f"{file_names[0]}": 300, # cytokeratin
    f"{file_names[1]}": 1200 # pNDRG1
}

reference_sample = "#1"

# ==========
# Loop over files and calculate percentile
# ==========

for key, value in percentile_threshold.items():
    file_name = key
    threshold = value
    file_name_stem = Path(file_name).stem

    df = pd.read_csv(f"{folder_path}{file_name}", sep="\t")

    result_percentile_threshold = map_percentile_threshold(
        df,
        reference_sample,
        threshold
    )

    result_percentile_threshold.to_csv(
        f"{folder_path}{file_name_stem}_percentile_threshold.txt",
        sep="\t",
        index = False
    )

    result_percentile_threshold.to_excel(
        f"{folder_path}{file_name_stem}_percentile_threshold.xlsx",
        index = False
    )

    print(f"{key} done!\n")
