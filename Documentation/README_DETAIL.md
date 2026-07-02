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

- 50% from 2022
- 50% from 2023

The original sampling procedure is not provided because SSP Cloud has made upstream changes to the JOCAS database since the datasets were first sampled. As a result, rerunning the original sampling notebooks (even with the same random seed) would not reproduce the exact same samples.

To ensure full reproducibility, we instead provide the notebooks `rebuild_train.ipynb` and `rebuild_test.ipynb`, which reconstruct the original datasets from the identifiers of the sampled observations used in this study.

The reconstruction notebooks require two publicly available files:

- train_set_ids_labels.csv: identifiers and manual labels for the training sample.
- test_set_ids_labels.csv: identifiers and manual labels for the test sample.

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

After executing the reconstruction notebooks, the reconstructed datasets are written to the user's S3 bucket in the following directories:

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

## 4. Keyword-Search Algorithm

### 4.1 Algorithm Overview

We implemented the keyword-search algorithm on SSP Cloud to identify job advertisements mentioning non-flexible work schedules. Although the manual annotation distinguishes between `no`, `flex`, and `no_flex`, the algorithm is designed specifically to identify observations labelled as `no_flex`.

The algorithm first preprocesses the job-advertisement text by converting it to lowercase, removing blank spaces, and correcting recurrent encoding issues.

It then combines two complementary search strategies:

- **Strict regular-expression matching**, which detects exact keyword patterns.
- **Fuzzy matching**, which allows approximate matches when the Levenshtein distance between the detected expression and the reference keyword is less than 5 characters.

A fuzzy match is retained only when the detected expression is sufficiently similar to its corresponding reference keyword.

Finally, the algorithm applies a set of exclusion rules. Whenever an exclusion keyword appears within 50 characters of a detected match, the match is treated as a false positive and the observation is not flagged.

---

### 4.2 Training and Calibration

The training and calibration procedure is implemented in:

[`keyword_train.ipynb`](Codes/keyword_train.ipynb)

As part of the calibration process, the algorithm was run twice on the labelled training dataset: once using the initial keyword specification and once using the revised keyword specification.

This allowed us to evaluate whether incremental modifications improved classification performance.

For each training input file, the notebook produces an output file containing the predicted labels, the detected expressions, the exclusion diagnostics, and the classification results. These processed training files are stored in our S3 bucket:

[`Data/Temp_data/Train`](Data/Temp_data/Train)

using the naming convention:

`sampled_train_n_onyxia.xlsx`

Classification performance was evaluated on the complete **600-observation training sample**, separately for the initial and revised keyword specifications. The corresponding performance metrics are saved in the same directory as:

`keyword_metrics_train.xlsx`

---

### 4.3 Evaluation on the Test Dataset

The notebook below serves two purposes: it evaluates the final keyword-search algorithm on the labelled test dataset and then applies the validated algorithm to the full JOCAS database.

[`keyword_full.ipynb`](Codes/keyword_full.ipynb)

The final version of the keyword-search algorithm was then applied to the labelled test dataset.

For each test input file, the notebook produces an output file containing the predicted labels, the detected expressions, the exclusion diagnostics, and the classification results. These processed test files are stored in the S3 bucket:

[`Data/Temp_data/Test`](Data/Temp_data/Test)

using the naming convention:

`sampled_test_n_onyxia.xlsx`

Classification performance was evaluated on the complete **400-observation test sample** using the final keyword specification. The corresponding performance metrics are saved in the same directory as:

`keyword_metrics_test.xlsx`

The overall classification performance of the keyword-search algorithm is summarized below.

| Dataset | Specification | Accuracy | Precision | Recall | F1-score |
|:--------|:-------------|---------:|----------:|--------:|---------:|
| Training | Initial | 98.50% | 98.41% | 94.66% | 96.50% |
| Training | Revised | 98.50% | 98.41% | 94.66% | 96.50% |
| Test | Final | 87.50% | 97.67% | 63.64% | 77.06% |

---

### 4.4 Application to the Full JOCAS Database

After validation on the test dataset, the same notebook is used to apply the final keyword-search algorithm to the complete JOCAS database covering the years **2021–2023**.

[`keyword_full.ipynb`](Codes/keyword_full.ipynb)

Because each monthly dataset contains several million job advertisements, the algorithm was executed separately for each month of each year.

The monthly output files generated by the algorithm are stored in:

- [`Data/Output_data/Text_analysis_data/Text_analysis_2021`](Data/Output_data/Text_analysis_data/Text_analysis_2021)
- [`Data/Output_data/Text_analysis_data/Text_analysis_2022`](Data/Output_data/Text_analysis_data/Text_analysis_2022)
- [`Data/Output_data/Text_analysis_data/Text_analysis_2023`](Data/Output_data/Text_analysis_data/Text_analysis_2023)

These folders are located within:

[`Data/Output_data/Text_analysis_data`](Data/Output_data/Text_analysis_data)

The output files are saved in `.csv` format using the naming convention:

`text_analysis_202n_mois_j`

where:

- `n` corresponds to the year (`1`, `2`, or `3`);
- `j` corresponds to the month (`01`–`12`).

These monthly output files constitute the final dataset used in the empirical analysis.
