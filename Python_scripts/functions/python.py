import os
import pandas as pd
import numpy as np
from fitter import Fitter
from scipy.stats import lognorm

def load_and_preprocess_files(folder_path, file_paths, expected_columns):
    """
    Load and preprocess CSV files.

    Args:
        folder_path (str): Path to the folder containing CSV files.
        file_paths (list): List of file names.
        expected_columns (dict): Dictionary mapping expected column keys to possible names.

    Returns:
        list: A list of processed DataFrames (one per image).
        dict: Column mapping for use in fitting.
    """
    dfs = []
    final_column_mapping = {}

    for image in file_paths:
        print(f"\n🔹 Processing: {image}")
        file_path = os.path.join(folder_path, image)

        # Load CSV to check available columns first
        try:
            df_sample = pd.read_csv(file_path, nrows=1, sep = "\t")
            available_columns = df_sample.columns.tolist()
        except Exception as e:
            print(f"❌ Error loading {image}: {e}")
            continue

        # Dynamically map expected column names to available ones
        column_mapping = {}
        for key, possible_names in expected_columns.items():
            for name in possible_names:
                if name in available_columns:
                    column_mapping[key] = name
                    break
                else:
                    print(f"⚠️ Warning: {key} column not found in {image}. Skipping.")

        if not column_mapping:
            print(f"⚠️ Skipping {image} as no expected columns were found.")
            continue

        # Reload dataframe with only found columns
        try:
            df = pd.read_csv(
                file_path, 
                usecols = list(column_mapping.values()),
                sep = "\t"
            )
        except Exception as e:
            print(f"❌ Error loading selected columns in {image}: {e}")
            continue        

        # Remove outliers dynamically (only for present columns)
        outlier_limits = {}
        for key in list(expected_columns.keys())[1:]:
            if key in column_mapping:
                col_name = column_mapping[key]
                p01 = df[col_name].quantile(0.01)
                p99 = df[col_name].quantile(0.99)
                outlier_limits[col_name] = (p01, p99)

        # Filter outliers
        df_no_outlier = df.copy()
        for col, (p01, p99) in outlier_limits.items():
            df_no_outlier = df_no_outlier[(df_no_outlier[col] >= p01) & (df_no_outlier[col] <= p99)]

        if df_no_outlier.empty:
            print(f"⚠️ Skipping {image} as it became empty after outlier removal.")
            continue

        df_no_outlier["Image"] = os.path.splitext(os.path.basename(image))[0]

        dfs.append(df_no_outlier)

        # Save column mapping for later use
        final_column_mapping = column_mapping  

    if dfs:
        return dfs, final_column_mapping
    else:
        print("⚠️ No valid data loaded.")
        return [], {}

def fitting_and_tabling(bin_sizes, dfs, column_mapping, col_name):
    """
    Fitting and saving the result for later plotting.

    Args:
        bin_sizes (dict): Dictionary mapping expected column keys to possible bin sizes.
        dfs (list): A list of processed DataFrames (one per image).
        column_mapping (dict): Column mapping for use in fitting.

    Returns:
        result_table (DataFrame): Histogram and lognorm fitted pdf/cdf/params
        lognorm_params_table (DataFrame): lognorm params
    """

    # Define bin width for histogram and fitting
    bin_width = bin_sizes.get(col_name)

    # Store results from all samples
    table_results = []
    table_lognorm_params = []

    for idx, df in enumerate(dfs):
        image_name = df["Image"].iloc[0]
        print(f"\nfitting {image_name}")

        sample_number = f"#{idx + 1}"

        # Get relevant column name
        pNDRG1_col = column_mapping.get(col_name)

        x = df[pNDRG1_col]

        # Define bin edges based on min and max values
        min_val = x.min()
        max_val = x.max()
        bins = np.arange(min_val, max_val + bin_width, bin_width)

        # Fit log-normal distribution
        f = Fitter(x, distributions = ["lognorm"])
        f.fit()
        best_fit = f.get_best(method = "sumsquare_error")
        params = best_fit.get("lognorm", {})

        # ----------
        # Histogram
        # ----------

        counts, edges = np.histogram(
            x,
            bins = bins
        )

        # Histogram bin centers
        bin_x = (edges[:-1] + edges[1:]) / 2

        # stat = "probability"
        probability = counts / len(x)

        # Histogram density
        density = counts / (len(x) * bin_width)

        # ----------
        # Fitted PDF / CDF
        # ----------

        # Compute fitted PDF and CDF at the same resolution as histogram
        pdf_values = lognorm.pdf(bin_x, *params.values())
        pdf_values *= bin_width
    
        cdf_values = lognorm.cdf(bin_x, *params.values())
    
        # ----------
        # Create table for this sample
        # ----------
        result = pd.DataFrame({
            "Image": image_name,
            "sample": sample_number,

            "xmin": edges[:-1],
            "xmax": edges[1:],
            "x": bin_x,

            "count": counts,
            "probability": probability,
            "density": density,

            "pdf": pdf_values,
            "cdf": cdf_values,

            "location": params["loc"],
            "shape": params["s"],
            "scale": params["scale"],

            "n": len(x)
        })

        table_results.append(result)

        # ----------
        # Save log-normal parameters
        # ----------
        result_params = pd.DataFrame({
            "Image": image_name,
            "sample": sample_number,
            "loc": params["loc"],
            "shape": params["s"],
            "scale": params["scale"],
            "n": [len(x)]
        })

        table_lognorm_params.append(result_params)

        print(f"Done fitting {image_name}\n")

    # ----------
    # Combine all samples into a single table
    # ----------
    result_table = pd.concat(
        table_results,
        ignore_index = True
    )

    lognorm_params_table = pd.concat(
        table_lognorm_params,
        ignore_index = True
    )

    print(f"Done of {col_name}!\n")

    return result_table, lognorm_params_table

def map_percentile_threshold(df, reference_sample, threshold):

    """
    Calculating cognate percentile threshold

    Args:
        df (DataFrame): lognorm params table
        reference_sample (str): Reference sample name
        threshold: Threshold

    Returns:
        result_percentile_threshold (DataFrame): Cognate percentile threshold
    """
    
    # Reference rows/samples/parameters
    ref = df[df["sample"] == reference_sample].iloc[0]

    # Percentile from threshold
    percentile = lognorm.cdf(
        threshold,
        s = ref["shape"],
        loc = ref["loc"],
        scale = ref["scale"]
    )

    # Calculate cognate threshold for every sample
    result_percentile_threshold = df[["Image", "sample"]].copy()

    result_percentile_threshold["percentile"] = percentile

    result_percentile_threshold["threshold"] = df.apply(
        lambda row: lognorm.ppf(
            percentile,
            s = row["shape"],
            loc = row["loc"],
            scale = row["scale"]
        ),
        axis = 1
    )

    return result_percentile_threshold