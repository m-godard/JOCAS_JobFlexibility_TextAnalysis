# JOCAS Keyword Search Algorithm

## 1. Introduction

This repository develops a keyword-search algorithm to identify non-flexible work schedules in French online job advertisements (JOCAS database). Its purpose is to document the methodology used to develop this algorithm, to make the workflow transparent and reproducible, and to provide a guide for building a similar algorithm. 

The notebook below implements the final keyword-search algorithm on the full JOCAS dataset and assesses its performance. Performance is evaluated using a test dataset in which we hand-labeled job advertisements according to whether they advertise non-flexible work schedules.

[`keyword_full.ipynb`](Codes/keyword_full.ipynb)

Detailed documentation of the methodology, data construction, annotation procedure, and implementation is available in:

[`README_DETAIL.md`](Documentation/README_DETAIL.md)

The performance of the final keyword-search algorithm on the test dataset (see > Data) is summarized below.

| Dataset | Specification | Accuracy | Precision | Recall | F1-score |
|:--------|:-------------|---------:|----------:|--------:|---------:|
| Test | Final | 87.50% | 97.67% | 63.64% | 77.06% |

### Figure 1. Correlation Measure

![Figure 1](Documentation/Graph1.png)

**This Figures shows...**

The objective of this project is to identify job postings that mention **non-flexible work schedules**. We define a job posting as non-flexible when it explicitly states that employees are expected to follow a predefined work schedule over which they have little or no control. Jobs in which employees have some flexibility in choosing their work schedule ex ante, but no flexibility once that schedule has been set, are also classified as having a **non-flexible work schedule** (e.g., the French 3*8 shift system).

To do this, we use information from the **JOCAS database**, in particular the variable `description_full`, which contains the full text description of each job posting.

The JOCAS database is maintained by **DARES**, the research office of the French Ministry of Labour. It collects online job postings in France from around fifteen websites. This source is especially relevant because online publication has become the dominant channel for job offers: 95% of job offers were published online in 2016, compared with 53% in 2005.

The job postings are scraped daily using Python and categorized by location, occupation, and contract type through a machine learning algorithm. The scale of the database is substantial: there is a daily stock of at least 5,000 job offers on specialized websites and 10,000 on generalist websites such as France Travail, formerly Pôle Emploi. In 2024, the dataset contained more than 28 million job offers.

This README does not detail how to use the SSP Cloud environment or access the JOCAS database. For these aspects, readers are encouraged to consult the public guide provided by DARES:

[`guide_jocas_public.ipynb`](Codes/guide_jocas_public.ipynb)

Using the `description_full` variable, the keyword-search algorithm systematically identifies job advertisements that mention non-flexible work schedules.

### Figure 2. Example of `description_full`

![Figure 2](Documentation/figure2_description_full.png)

### Figure 3. Example of a non-flexible job advertisement

![Figure 3](Documentation/figure3_nonflexible_offer.png)

## Figure 4. Step-by-step guide to cloning the repository

After creating an account on the [Onyxia SSP Cloud Datalab](https://datalab.sspcloud.fr/), follow the steps below to clone the repository:

![Figure 4](Documentation/figure4_guide.png)
