# Full Documentation

This document describes the construction of the ground-truth datasets, the manual labelling process, and the implementation of the keyword-search algorithm used to identify non-flexible work schedules in job advertisements.

---

## 2. Sampling Ground-Truth Data

The training and test datasets were constructed using SSP Cloud to access the JOCAS database.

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

- [`Data/Input_data/Train_data/train_set_ids_labels.csv`](../Data/Input_data/Train_data/train_set_ids_labels.csv)
- [`Data/Input_data/Test_data/test_set_ids_labels.csv`](../Data/Input_data/Test_data/test_set_ids_labels.csv)

In addition, the reconstruction notebooks verify that:

- No duplicate observations exist within the training set.
- No duplicate observations exist within the test set.
- No observations overlap between the training and test sets.

The notebooks used for dataset reconstruction are available here:

- [`Codes/rebuild_train.ipynb`](../Codes/rebuild_train.ipynb)
- [`Codes/rebuild_test.ipynb`](../Codes/rebuild_test.ipynb)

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
| `no` | The job advertisement does not provide any information regarding the organization of working hours or the employee's work schedule. |
| `flex` | The job advertisement indicates that employees have some degree of autonomy or flexibility in determining their working hours or work schedule. |
| `no_flex` | The job advertisement specifies that employees are expected to follow a predefined work schedule. This includes fixed working hours, rotating schedules, shift work, day or night work, split shifts, predefined availability windows, or on-call periods during which employees are required to be available. |

The `no_flex` category focuses on the existence of predefined working hours rather than the possibility of choosing a schedule in advance. Consequently, advertisements describing fixed shifts, rotating schedules (e.g., 2×8 or 3×8), day or night work, split shifts, predefined availability windows (morning, afternoon, evening), or on-call duties are classified as `no_flex`. Conversely, simply mentioning the days worked, without specifying working hours or scheduling constraints, is not sufficient for an advertisement to receive the `no_flex` label.

This annotation procedure was applied to all **1,000** sampled job advertisements. The resulting labelled datasets constitute the ground-truth data used to develop and evaluate the keyword-search algorithm.

---

## 4. Keyword-Search Algorithm

### 4.1 Algorithm Overview

The keyword-search algorithm was implemented on SSP Cloud to identify job advertisements mentioning non-flexible work schedules. Although the manual annotation distinguishes between `no`, `flex`, and `no_flex`, the algorithm is designed specifically to identify observations labelled as `no_flex`.

The algorithm begins by preprocessing the job-advertisement text, converting it to lowercase, removing blank spaces, and correcting recurrent encoding issues.

It then combines two complementary search strategies:

- **Strict regular-expression matching**, which detects exact keyword patterns.
- **Fuzzy matching**, which allows approximate matches when the Levenshtein distance between the detected expression and the reference keyword is less than 5 characters.

A fuzzy match is retained only when the detected expression is sufficiently similar to its corresponding reference keyword.

Finally, the algorithm applies a set of exclusion rules. Whenever an exclusion keyword appears within 50 characters of a detected match, the match is treated as a false positive and the observation is not flagged.

---

### 4.2 Calibration and Evaluation on the Ground-Truth Data

The calibration and evaluation procedure is implemented in:

[`keyword_calibration.ipynb`](../Codes/keyword_calibration.ipynb)

The notebook processes both the labelled **training and test datasets**. On the training sample, the algorithm is run using both the initial and revised keyword specifications to assess whether incremental modifications improve classification performance. The final revised specification is then evaluated on the labelled test dataset to measure its out-of-sample performance.

For each training input file, the notebook produces an output file containing the predicted labels, the detected expressions, the exclusion diagnostics, and the classification results. These processed training files are stored in our S3 bucket:

[`Data/Temp_data/Train`](../Data/Temp_data/Train)

using the naming convention:

`sampled_train_n_onyxia.xlsx`

Classification performance was evaluated on the complete **600-observation training sample**, separately for the initial and revised keyword specifications. The corresponding performance metrics are saved in the same directory as:

`keyword_metrics_train.xlsx`

#### Evaluation on the Test Dataset

The same notebook then applies the final revised keyword specification to the labelled test dataset.

For each test input file, the notebook produces an output file containing the predicted labels, the detected expressions, the exclusion diagnostics, and the classification results. These processed test files are stored in the S3 bucket:

[`Data/Temp_data/Test`](../Data/Temp_data/Test)

using the naming convention:

`sampled_test_n_onyxia.xlsx`

Classification performance was evaluated on the complete **400-observation test sample** using the final revised keyword specification. The corresponding performance metrics are saved in the same directory as:

`keyword_metrics_test.xlsx`

**Overall classification performance**

| Dataset | Specification | Accuracy | Precision | Recall | F1-score |
|:--------|:-------------|---------:|----------:|--------:|---------:|
| Training | Initial | 98.50% | 98.41% | 94.66% | 96.50% |
| Training | Revised | 98.50% | 98.41% | 94.66% | 96.50% |
| Test | Final Revised | 87.50% | 97.67% | 63.64% | 77.06% |

---

### 4.3 Application to the Full JOCAS Database

After calibration and validation on the ground-truth datasets, the final keyword-search algorithm is applied to the complete JOCAS database covering the years **2021–2023** using the notebook:

[`keyword_algo.ipynb`](../Codes/keyword_algo.ipynb)

The notebook applies the validated keyword-search algorithm to the complete JOCAS database and exports the resulting output files.

Because each monthly dataset contains several million job advertisements, the algorithm was executed separately for each month of each year.

The monthly output files generated by the algorithm are stored in:

- [`Data/Output_data/Text_analysis_data/Text_analysis_2021`](Data/Output_data/Text_analysis_data/Text_analysis_2021)
- [`Data/Output_data/Text_analysis_data/Text_analysis_2022`](Data/Output_data/Text_analysis_data/Text_analysis_2022)
- [`Data/Output_data/Text_analysis_data/Text_analysis_2023`](Data/Output_data/Text_analysis_data/Text_analysis_2023)

These folders are located within:

[`Data/Output_data/Text_analysis_data`](../Data/Output_data/Text_analysis_data)

The output files are saved in `.csv` format using the naming convention:

`text_analysis_202n_mois_j.csv`

where:

- `n` corresponds to the year (`1`, `2`, or `3`);
- `j` corresponds to the month (`01`–`12`).

These monthly output files constitute the final dataset used in the empirical analysis.
