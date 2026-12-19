# import kagglehub

# Download latest version
# path = kagglehub.dataset_download("rivalytics/saas-subscription-and-churn-analytics-dataset")

# print("Y:\saas-churn-portfolio\data\raw:", path) 

import os
import shutil
import kagglehub

# 1. Get the cached dataset path (already downloaded, so this runs instantly)
cache_path = kagglehub.dataset_download("rivalytics/saas-subscription-and-churn-analytics-dataset")

# 2. Define your target folder on the Y: drive using a raw string (r"...")
target_folder = r"Y:\saas-churn-portfolio\data\raw"
os.makedirs(target_folder, exist_ok=True)

# 3. Copy all extracted files into Y:\saas-churn-portfolio\data\raw
copied_files = []
for file_name in os.listdir(cache_path):
    source_file = os.path.join(cache_path, file_name)
    if os.path.isfile(source_file):
        shutil.copy(source_file, target_folder)
        copied_files.append(file_name)

print("Success! Files copied to:", target_folder)
print("Files ready for EDA:", copied_files)