# Full Documentation

This document describes the construction of the ground-truth datasets, the manual labelling process, and the implementation of the keyword-search algorithm used to identify non-flexible work schedules in job advertisements.

---

## 2. Sampling Ground-Truth Data

The training and testing datasets were constructed using SSP Cloud to access the JOCAS database.

A total of 1,000 job advertisements were randomly sampled from all available job platforms over the 2021–2023 period. Of these, 600 observations were allocated to the training set and 400 to the test set. The sampled observations were then divided into ten Excel files (`.xlsx`), each containing 100 observations.

The temporal distribution of the sampled observations is as follows:

### Training Set

- 32% from 2021
- 39% from 2022
- 29% from 2023

### Test Set

- XX% from 2021
- XX% from 2022
- XX% from 2023

The original sampling procedure is not provided because SSP Cloud has made upstream changes to the JOCAS database since the datasets were first sampled. As a result, rerunning the original sampling notebooks (even with the same random seed) would not reproduce the exact same samples.

To ensure full reproducibility, we instead provide the notebooks `rebuild_train.ipynb` and `rebuild_test.ipynb`, which reconstruct the original datasets from the identifiers of the sampled observations used in this study.

The reconstruction process requires the following files:

- `train_set_ids_labels.csv`
- `test_set_ids_labels.csv`

These files contain the JOCAS identifier for each sampled observation, together with the manually assigned value of the `flex` variable.

The files are available at:

- [`Data/Input_data/Train_data/train_set_ids_labels.csv`](Data/Input_data/Train_data/train_set_ids_labels.csv)
- [`Data/Input_data/Test_data/test_set_ids_labels.csv`](Data/Input_data/Test_data/test_set_ids_labels.csv)

In addition, the reconstruction notebooks verify that:

- No duplicate observations exist within the training set.
- No duplicate observations exist within the test set.
- No observations overlap between the training and test sets.

The notebooks used for dataset reconstruction are available here:

- [`Codes/rebuild_train.ipynb`](Codes/rebuild_train.ipynb)
- [`Codes/rebuild_test.ipynb`](Codes/rebuild_test.ipynb)

Once the notebooks have been executed, the reconstructed datasets are stored in the user's S3 bucket under:

- `Data/Input_data/Train_data`
- `Data/Input_data/Test_data`

### Training Set Files

- `sampled_train_1.xlsx`
- `sampled_train_2.xlsx`
- `sampled_train_3.xlsx`
- `sampled_train_4.xlsx`
- `sampled_train_5.xlsx`
- `sampled_train_6.xlsx`

### Test Set Files

- `sampled_test_1.xlsx`
- `sampled_test_2.xlsx`
- `sampled_test_3.xlsx`
- `sampled_test_4.xlsx`

---

## 3. Manual Labelling of the Ground-Truth Data

Once the training and test datasets had been reconstructed, each job advertisement was manually reviewed and annotated.

The annotation process focused on the `description_full` variable, which contains the textual description of the job advertisement. Based on the information provided in this field, a categorical variable named `flex` was assigned to each observation.

The `flex` variable takes one of the following values:

| Label | Definition |
|---|---|
| `no` | The job advertisement does not provide information regarding the work schedule. |
| `flex` | The job advertisement indicates that employees have some degree of autonomy or flexibility over their work schedule. |
| `no_flex` | The job advertisement specifies a fixed work schedule that employees are expected to follow. |

This annotation procedure was applied to all 1,000 sampled job advertisements. The resulting labelled datasets were then saved in `.xlsx` format and used as the ground-truth data for the development and evaluation of the keyword-search algorithm.

---

## 4. Running the Keyword-Search Algorithm

On SSP Cloud, we implemented a keyword-search algorithm to identify job advertisements mentioning non-flexible work schedules. Although the manual annotation distinguishes between `no`, `flex`, and `no_flex`, the algorithm is designed specifically to detect observations labelled as `no_flex`.

We first preprocess the job-advertisement text by converting it to lowercase, removing blank spaces, and correcting recurrent encoding issues. The algorithm then combines two keyword-search strategies. The first is a strict regular-expression search, which detects exact keyword patterns. The second is a fuzzy matching procedure, which allows approximate matches based on Levenshtein distance. A match is flagged only when the detected expression is sufficiently close to the corresponding reference keyword. Finally, we apply exclusion rules: when an exclusion keyword appears too close to a flagged expression, the match is treated as a false positive and is not flagged.

As part of the calibration process, the algorithm was run twice on the labelled training dataset: once using the initial keyword specification and once using the revised specification. This allowed us to evaluate whether marginal modifications improved classification performance.

[`Data/Temp_data/Train`](Data/Temp_data/Train)

under the naming convention:

`sampled_train_n_onyxia.xlsx`

The performance metrics were computed once on the full 600-observation training sample, separately for the initial and revised keyword specifications.

Then as part of the evaluation procedure, the algorithm was run on the labelled test datasets.The resulting output files for each test sample were saved on our S3 bucket:

[`Data/Temp_data/Test`](Data/Temp_data/Test)

under the naming convention:

`sampled_test_n_onyxia.xlsx`

The performance metrics were computed once on the full 400-observation test sample, using the final keyword specification.

Lastly, the keyword search algorithm was adapted to process the full JOCAS dataset covering the years 2021, 2022, and 2023. The algorithm was subsequently applied to the complete JOCAS dataset for all job advertisements published between 2021 and 2023. 

Because each monthly dataset contains several million observations, the algorithm was executed separately for each month within each year. The outputs were saved by month in the directories: 

- [`Text_analysis_2021`](Data/Output_data/Text_analysis_data/Text_analysis_2021)
- [`Text_analysis_2022`](Data/Output_data/Text_analysis_data/Text_analysis_2022)
- [`Text_analysis_2023`](Data/Output_data/Text_analysis_data/Text_analysis_2023)

located within:

[`Data/Output_data/Text_analysis_data`](Data/Output_data/Text_analysis_data)

The outputs were saved in `.csv` format using the naming convention:

`text_analysis_202n_mois_j`

where:
- `n` corresponds to the year (`1`, `2`, or `3`)
- `j` corresponds to the month (`01` to `12`)
