# JOCAS Keyword Search Algorithm

## 1. Introduction

This README documents the steps and methodology used to construct a keyword search algorithm. Its purpose is to make the workflow transparent and reproducible, and to help readers understand how to build a similar algorithm.

The objective of this project is to identify job postings that mention **non-flexible work schedules**. We define a job posting as non-flexible when it explicitly states that prospective employees must follow a given work schedule that they cannot determine themselves.

To do this, we use information from the **JOCAS database**, in particular the variable `description_full`, which contains the full text description of each job posting.

The JOCAS database is maintained by **DARES**, the research office of the French Ministry of Labour. It collects online job postings in France from around fifteen websites. This source is especially relevant because online publication has become the dominant channel for job offers: 95% of job offers were published online in 2016, compared with 53% in 2005.

The job postings are scraped daily using Python and categorized by location, occupation, and contract type through a machine learning algorithm. The scale of the database is substantial: there is a daily stock of at least 5,000 job offers on specialized websites and 10,000 on generalist websites such as France Travail, formerly Pôle Emploi. In 2024, the dataset contained more than 28 million job offers.

Using the `description_full` variable, we aim to systematically identify job offers that mention non-flexible working hours.

## Figures

### Figure 1. Example of `description_full`

![Figure 1 placeholder](figures/figure1_description_full.png)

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
