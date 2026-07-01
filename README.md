# JOCAS Keyword Search Algorithm

## 1. Introduction

This README documents the steps and methodology used to construct a keyword search algorithm. Its purpose is to make the workflow transparent and reproducible, and to help readers understand how to build a similar algorithm. 

The notebook below applies the final keyword algorithm to the full dataset and reports its performance on the public test dataset:

[`keyword_full.ipynb`](Codes/keyword_full.ipynb)

The objective of this project is to identify job postings that mention **non-flexible work schedules**. We define a job posting as non-flexible when it explicitly states that prospective employees must follow a given work schedule that they cannot determine themselves.

To do this, we use information from the **JOCAS database**, in particular the variable `description_full`, which contains the full text description of each job posting.

The JOCAS database is maintained by **DARES**, the research office of the French Ministry of Labour. It collects online job postings in France from around fifteen websites. This source is especially relevant because online publication has become the dominant channel for job offers: 95% of job offers were published online in 2016, compared with 53% in 2005.

The job postings are scraped daily using Python and categorized by location, occupation, and contract type through a machine learning algorithm. The scale of the database is substantial: there is a daily stock of at least 5,000 job offers on specialized websites and 10,000 on generalist websites such as France Travail, formerly Pôle Emploi. In 2024, the dataset contained more than 28 million job offers.

This README does not detail how to use the SSP Cloud environment or access the JOCAS database. For these aspects, readers are encouraged to consult the public guide provided by DARES:

[`guide_jocas_public.ipynb`](Codes/guide_jocas_public.ipynb)

Using the `description_full` variable, we aim to systematically identify job offers that mention non-flexible working hours.

### Figure 1. Example of `description_full`

![Figure 1](Documentation/figure1_description_full.png)

### Figure 2. Example of non-flexible job offer

![Figure 2](Documentation/figure2_nonflexible_offer.png)

## Figure 3. Step-by-step guide to cloning the repository

After creating an account on the [Onyxia SSP Cloud Datalab](https://datalab.sspcloud.fr/), follow the steps below to clone the repository:

![Figure 3](Documentation/figure3_guide.png)

## Full Documentation

For the complete methodology, data construction process, manual labelling procedure, and implementation details, see:

[Full Documentation](Documentation/README_DETAIL.md)
