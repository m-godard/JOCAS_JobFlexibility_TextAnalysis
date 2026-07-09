# JOCAS Keyword Search Algorithm

## 1. Introduction

This repository presents a keyword-search algorithm for identifying non-flexible work schedules in French online job advertisements from the **JOCAS database**. It documents the methodology, provides a transparent and reproducible workflow, and serves as a guide for developing similar keyword-search algorithms.

The repository's main notebook implements the final keyword-search algorithm on the full **JOCAS dataset**.

[`keyword_algo.ipynb`](Codes/keyword_algo.ipynb)

Users who simply wish to run the algorithm can start with this notebook. Those interested in understanding how the algorithm was developed should consult [`README_DETAIL.md`](Documentation/README_DETAIL.md), which provides detailed documentation on the methodology, data construction, annotation procedure, implementation, and notebook workflow.

The performance of the final keyword-search algorithm on the test dataset (available in [`test_set_ids_labels.csv`](Data/Input_data/Test_data/test_set_ids_labels.csv)) is summarized below.

| Dataset | Specification | Accuracy | Precision | Recall | F1-score |
|:--------|:-------------|---------:|----------:|--------:|---------:|
| Test | Final | 87.50% | 97.67% | 63.64% | 77.06% |

### Figure 1. Correlation Between the ECT and JOCAS Measures of Non-Flexible Work Schedules

![Figure 1](Documentation/Graph1.png)

This figure shows the correlation between the direct measure of non-flexible work schedules obtained from the **2019 Enquête Conditions de Travail (ECT)** and the predicted measure produced by the **JOCAS text-classification algorithm**. Each observation corresponds to a **ROME occupation code**. The x-axis reports the share of workers with non-flexible work schedules in the ECT survey, while the y-axis reports the share of job advertisements classified by the algorithm as having non-flexible work schedules in the JOCAS data.

The objective of this project is to identify job postings that mention **non-flexible work schedules**. We define a job posting as non-flexible when it explicitly states that employees are expected to follow a predefined work schedule over which they have little or no control. Jobs in which employees can choose their work schedule initially, but have no flexibility once it has been set, are also classified as having a non-flexible work schedule (e.g., the French 3×8 shift system).

To identify these job postings, the algorithm uses the `description_full` variable from the **JOCAS database**, which contains the full text of each job advertisement.

The JOCAS database is maintained by **DARES**, the statistical and research department of the French Ministry of Labour. It collects online job postings in France from approximately fifteen websites. This source is particularly relevant because online publication has become the primary channel for advertising job vacancies. In 2016, 95% of job offers were published online, compared with 53% in 2005.

Job postings are scraped daily using Python and classified by location, occupation, and contract type using a machine learning algorithm. The scale of the database is substantial: there is a daily stock of at least 5,000 job offers on specialized websites and 10,000 on generalist websites such as France Travail, formerly Pôle Emploi. In 2024, the dataset contained more than 28 million job offers.

This README does not describe how to use the **SSP Cloud environment** or access the JOCAS database. For these aspects, readers are encouraged to consult the public guide provided by DARES:

[`guide_jocas_public.ipynb`](Codes/guide_jocas_public.ipynb)

Figure 2 illustrates the `description_full` variable, while Figure 3 provides an example of a job advertisement classified as having a non-flexible work schedule.

### Figure 2. Example of `description_full`

![Figure 2](Documentation/figure2_description_full.png)

### Figure 3. Example of a non-flexible job advertisement

![Figure 3](Documentation/figure3_nonflexible_offer.png)

### Figure 4. Step-by-step guide for cloning the repository

After creating an account on the [Onyxia SSP Cloud Datalab](https://datalab.sspcloud.fr/), follow the guide below to clone the repository.

![Figure 4](Documentation/figure4_guide.png)
