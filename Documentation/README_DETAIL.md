# Full Documentation

This document describes the construction of the ground-truth datasets, the manual labelling process, and the implementation of the keyword-search algorithm used to identify non-flexible work schedules in job advertisements.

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

## Reconstructing the Datasets

The original sampling procedure is not provided because SSP Cloud has made upstream changes to the JOCAS database since the datasets were first sampled. As a result, rerunning the original sampling notebooks—even with the same random seed—would not reproduce the exact same samples.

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

The figure below summarizes the construction process of the ground-truth dataset.

### Figure 3. Ground-Truth Dataset Construction

![Ground-Truth Dataset Construction](figure3_ground_truth_data.png)

---

## 3. A) Manually Labelling the Sampled Training Data

Within the directory:

[`Data/Train_data`](Data/Train_data)

the folder:

[`Train_data_raw`](Data/Train_data/Train_data_raw)

contains the sampled training datasets without manual annotations.

The manually labelled versions of these datasets are stored in:

[`Train_data_label`](Data/Train_data/Train_data_label)

The manual annotation process focuses on the variable `description_full`, which is stored as a string variable and contains a short textual description of the job advertisement.

Next to this variable, we created a categorical string variable named `flex`, which takes the following values:

| Label | Definition |
|---|---|
| `no` | No information regarding the job’s work schedule |
| `some_flex` | The job advertisement allows a certain degree of autonomy over the work schedule |
| `no_flex` | The job advertisement specifies a fixed work schedule that employees must follow |

This annotation procedure was repeated for all nine training samples. The labelled datasets were saved in `.xlsx` format in:

[`Data/Train_data/Train_data_label`](Data/Train_data/Train_data_label)

using the naming convention:

`sampled_train_n_notes.xlsx`

where `n` corresponds to the number of the respective training sample.

---

## 3. B) Manually Labelling the Sampled Test Data

Within the directory:

[`Data/Test_data`](Data/Test_data)

the folder:

[`Test_data_raw`](Data/Test_data/Test_data_raw)

contains the sampled test datasets without manual annotations.

The manually labelled versions of these datasets are stored in:

[`Test_data_label`](Data/Test_data/Test_data_label)

The manual annotation process focuses on the variable `description_full`, which is stored as a string variable and contains a short textual description of the job advertisement.

Next to this variable, we created a categorical string variable named `flex`, which takes the following values:

| Label | Definition |
|---|---|
| `no` | No information regarding the job’s work schedule |
| `flex` | The job advertisement allows a certain degree of autonomy over the work schedule |
| `no_flex` | The job advertisement specifies a fixed work schedule that employees must follow |

This annotation procedure was repeated for all six test samples. The labelled datasets were saved in `.xlsx` format in:

[`Data/Test_data/Test_data_label`](Data/Test_data/Test_data_label)

using the naming convention:

`sampled_test_n_notes.xlsx`

where `n` corresponds to the number of the respective test sample.

---

## 4. A) Running the Keyword Search Algorithm: Training Data

The keyword search algorithm was initially implemented in Stata using regular expressions. The corresponding Stata script is available in:

[`Codes/Stata_Codes/Keyword.do`](Codes/Stata_Codes/Keyword.do)

The algorithm was applied to the nine randomly sampled training datasets. Although the annotation process includes the category `some_flex`, the objective of the algorithm is specifically to identify observations labelled as `no_flex`.

As part of the calibration process, the algorithm was run twice on the labelled training datasets:

`sampled_train_n_notes.xlsx`

to evaluate whether marginal modifications improved classification performance. The corresponding output files for each training sample were saved in:

[`Data/Temp_data/Train`](Data/Temp_data/Train)

under the naming convention:

`sample_train_n_stata.xlsx`

The algorithm was subsequently applied to the complete datasets:

- [`day1.xlsx`](Data/Input_data/day1.xlsx)
- [`day2.xlsx`](Data/Input_data/day2.xlsx)
- [`day3.xlsx`](Data/Input_data/day3.xlsx)

located in:

[`Data/Input_data`](Data/Input_data)

The resulting outputs were saved in both `.xlsx` and `.dta` formats in:

[`Data/Temp_data/Train`](Data/Temp_data/Train)

using the following filenames:

- `day_1_keyword_stata`
- `day_2_keyword_stata`
- `day_3_keyword_stata`

The same algorithm was later adapted to a Jupyter Notebook environment and reproduced on the SSP Cloud. The adapted notebook is available in:

[`keyword_train.ipynb`](Codes/Onyxia_Codes/keyword_train.ipynb)

The corresponding outputs are stored in the same directory:

[`Data/Temp_data/Train`](Data/Temp_data/Train)

using the same naming convention with the suffix `onyxia`.

---

## 4. B) Running the Keyword Search Algorithm: Full Dataset and Test Data

On the SSP Cloud, the keyword search algorithm was adapted to process the full JOCAS dataset covering the years 2021, 2022, and 2023. The corresponding Jupyter Notebook is available in:

[`keyword_full.ipynb`](Codes/Onyxia_Codes/keyword_full.ipynb)

The algorithm uses regular expressions to identify job advertisements mentioning non-flexible work schedules. Although the manual annotation process includes the category `flex`, the objective of the algorithm is specifically to identify observations labelled as `no_flex`.

As part of the evaluation procedure, the algorithm was run twice on the labelled test datasets:

`sampled_test_n_notes.xlsx`

to assess whether marginal modifications improved classification performance. The resulting output files for each test sample were saved in:

[`Data/Temp_data/Test`](Data/Temp_data/Test)

under the naming convention:

`sample_test_n_onyxia.xlsx`

These files were stored directly in the personal S3 bucket.

The algorithm was subsequently applied to the complete JOCAS dataset for all job advertisements published between 2021 and 2023.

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
