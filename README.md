# JOCAS Keyword Search Algorithm

## 1. Introduction

This README documents the steps and methodology used to construct a keyword search algorithm. Its purpose is to make the workflow transparent and reproducible, and to help readers understand how to build a similar algorithm.

The objective of this project is to identify job postings that mention **non-flexible work schedules**. We define a job posting as non-flexible when it explicitly states that prospective employees must follow a given work schedule that they cannot determine themselves.

To do this, we use information from the **JOCAS database**, in particular the variable `description_full`, which contains the full text description of each job posting.

The JOCAS database is maintained by **DARES**, the research office of the French Ministry of Labour. It collects online job postings in France from around fifteen websites. This source is especially relevant because online publication has become the dominant channel for job offers: 95% of job offers were published online in 2016, compared with 53% in 2005.

The job postings are scraped daily using Python and categorized by location, occupation, and contract type through a machine learning algorithm. The scale of the database is substantial: there is a daily stock of at least 5,000 job offers on specialized websites and 10,000 on generalist websites such as France Travail, formerly Pôle Emploi. In 2024, the dataset contained more than 28 million job offers.

This README does not detail how to use the SSP Cloud environment or access the JOCAS database. For these aspects, readers are encouraged to consult the public guide provided by DARES:

[`guide_jocas_public.ipynb`](Codes/Onyxia_Codes/guide_jocas_public.ipynb)

Using the `description_full` variable, we aim to systematically identify job offers that mention non-flexible working hours.

### Figure 1. Example of `description_full`

![Figure 1](Figures/figure1_description_full.png)

### Figure 2. Example of non-flexible job offer

![Figure 2 placeholder](figures/figure2_nonflexible_offer.png)

---

## 2. A) Sampling Ground Truth Data: Training Set

The ground truth training data was constructed from three CSV files:

- [`20200101_offers.csv`](Data/Input_data/20200101_offers.csv)
- [`20200102_offers.csv`](Data/Input_data/20200102_offers.csv)
- [`20200103_offers.csv`](Data/Input_data/20200103_offers.csv)

These files contain tabular data corresponding to web-scraped job advertisements in France for January 1st, 2nd, and 3rd, 2020, respectively. The job offers originate exclusively from the Pôle Emploi API.

The original files are located in:

[`Data/Input_data`](Data/Input_data)

For ease of processing, they were converted into Excel format within the same directory under the following names:

- [`day1.xlsx`](Data/Input_data/day1.xlsx)
- [`day2.xlsx`](Data/Input_data/day2.xlsx)
- [`day3.xlsx`](Data/Input_data/day3.xlsx)

Using Stata, we randomly sampled 300 observations from each daily file without replacement. The Stata do-file used for the sampling procedure is available here:

[`Sampling_train.do`](Codes/Stata_Codes/Sampling_train.do)

The sampled observations were then divided into nine Excel training samples of 100 observations each and saved in `.xlsx` format in:

[`Data/Train_data/Train_data_raw`](Data/Train_data/Train_data_raw)

The organization of the training samples is summarized below:

| Date | Training Samples |
|---|---|
| January 1st, 2020 | `sampled_train_1.xlsx` · `sampled_train_4.xlsx` · `sampled_train_7.xlsx` |
| January 2nd, 2020 | `sampled_train_2.xlsx` · `sampled_train_5.xlsx` · `sampled_train_8.xlsx` |
| January 3rd, 2020 | `sampled_train_3.xlsx` · `sampled_train_6.xlsx` · `sampled_train_9.xlsx` |

---

## 2. B) Sampling Ground Truth Data: Test Set

The test dataset was constructed using the SSP Cloud to access the JOCAS database.

A total of 600 job offers were randomly sampled from all available job platforms over the 2021–2023 period. The observations were divided into six unique samples of 100 observations each in `.xlsx` format.

The temporal distribution of the sampled observations is as follows:

- 32% from 2021
- 39% from 2022
- 29% from 2023

The test samples are stored in the personal S3 bucket under:

[`Data/Test_data/Test_data_raw`](Data/Test_data/Test_data_raw)

with the following filenames:

- `sampled_test_1.xlsx`
- `sampled_test_2.xlsx`
- `sampled_test_3.xlsx`
- `sampled_test_4.xlsx`
- `sampled_test_5.xlsx`
- `sampled_test_6.xlsx`

The Jupyter notebook used for the sampling procedure is available here:

[`sampling_test.ipynb`](Codes/Onyxia_Codes/sampling_test.ipynb)

Lastly, the figure below summarizes the construction process of the ground truth dataset.

### Figure 3. Ground Truth Data

![Figure 3 placeholder](figures/figure3_ground_truth_data.png)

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
