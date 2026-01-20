# Artifact for Hydra: Automatic Propagation of Profile Information through the Optimization Pipeline

# OOPSLA 2026

## Getting Started

### System Requirements

This artifact has been tested on x86_64 systems and requires around 4GB of available disk space. While it should support other architectures, compatibility has not been verified.

This artifact should run on any recent CPU (< 10 years old) with some amount of RAM (> 4GB).

### Dependencies

This artifact requires a docker installation with necessary privileges to build and run containers.

## Kick the Tires

All the dependencies, source code and benchmarks are downloaded through the Dockerfile. To build the image, run the following command on the Dockerfile directory:

```
$ docker build -t hydra-artifact .
```

The time for building the artifact will depend on the Internet speed to download the dependencies, but should take around 10 minutes to finish.

## Evaluation

All the experiment is contained inside the docker image and can be run with the `docker run` command. Since it takes around 6 hours to run, we recommend to run it in detached mode. To collect the results, we recommend to mirror some folders that are created inside the container. Hence, the recommended run command is:

```
$ docker run hydra-artifact \
    --rm -d --name hydra-experiments \
    -v $(pwd)/summarized_results:/app/Summarized_Results \
    -v $(pwd)/prediction_results:/app/Experiments/Profile_Prediction/CSV_Files \
    -v $(pwd)/projection_results:/app/Experiments/Profile_Projection/CSV_Files
```

You can inspect the state of the container by running the following command:

```
$ docker logs hydra-experiments
```

### Understanding the results

The `summarized_results` folder contains the CSV files and figures that reflect the results from Section 5 of the paper. The `prediction_results` and `projection_results` folders contain the detailed tables whose data are used to collect the results used in the paper.

For RQ1 and RQ3, the results are the average precision (shown in the last column) on the respective CSV file on `prediction_results` and `projection_results` folders.

For RQ2 and RQ4, we didn't include scripts and configuration to run the LLM experiment, due to involving monetary costs and needing very specific configurations. However, this artifact includes a script for generating the prompts, which is explained later in this Readme.

The benchmarks are constrained over the working benchmarks for `LLM_Pred` and `LLM_Proj`, respectively. Hence, the results are the average precision over this restricted benchmark.

For RQ5, the results are inside the `Opts` folder, contained inside the `Hash_Matching` and `Hist_Region` sub folders on the `projection_results` folder. There is a CSV file for each optimization, and a summary for each heuristic on the `final_results.csv` file inside this `Opts` folder.

For RQ6, the execution time is stored inside JSON files, which are kept inside the docker container and summed up for generating the CSV files. The results may differ depending on hardware, but it's expected that the random heuristics

## Optional: Generating prompts for running the LLM Prediction and Projection heuristics