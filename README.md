# Artifact for Hydra: Automatic Propagation of Profile Information through the Optimization Pipeline

# OOPSLA 2026

# Getting Started

## Introduction

This artifact contains the experiments for the paper **Hydra: Automatic Propagation of Profile Information through the Optimization Pipeline**. The goal of this paper is to explore different heuristics to enable profile information during the optimization phase of a compiler, either by predicting the profile or by projecting the profile from one version of the program to another.

## System Requirements

### Hardware

- **CPU**: x86_64 architecture
- **RAM**: 4GB minimum
- **Storage**: ~6GB free disk space (for Docker image and results)

### Software

- **Docker**: User must have privileges to build and run Docker containers

### Architecture Compatibility

This artifact has been tested only on x86_64 systems. While the Docker base image (Ubuntu 24.04) supports multiple architectures, compatibility with non-x86 platforms has not been verified.

## Dependencies

All dependencies are managed by the Docker container. The only external requirement is Docker Engine itself. To verify your Docker installation, run:

```bash
$ docker --version
```

# Kick the Tires

All dependencies, source code and benchmarks required to run the experiments are downloaded through the Dockerfile. To build the image, run the following command in the directory containing the Dockerfile:

```bash
$ docker build -t hydra-artifact .
```

The build time depends on Internet speed for downloading dependencies, but typically completes in 10-15 minutes.

After the build completes, you can verify the image is created successfully by running the `docker images` command and finding the image listed there.

# Evaluation

The complete experiment suite is contained within the docker image and can be executed using the `docker run` command. The experiment takes approximately 6 hours to complete, so we recommend running it in detached mode.

To collect the results, you need to mount specific folders from the container to your host system (you may need to create these directories first). The recommended commands are:

```bash
$ mkdir -p ll_files prediction_results profiles projection_results summarized_results
$ docker run hydra-artifact \
    --rm -d --name hydra-experiments \
    -v $(pwd)/prediction_results:/app/Experiments/Profile_Prediction/CSV_Files \
    -v $(pwd)/projection_results:/app/Experiments/Profile_Projection/CSV_Files \
    -v $(pwd)/ll_files:/app/Experiments/Profile_Projection/LL_Files \
    -v $(pwd)/profiles:/app/Experiments/Profile_Projection/Profiles/Old \
    -v $(pwd)/summarized_results:/app/Summarized_Results
```

**Important Notes**:

1. The container's working directory is `/app/` (set in the Dockerfile)
2. The entrypoint automatically executes the script that manages the experiment: `run_experiments.sh`
3. Results will be saved to the mounted directories on your host
4. The folders `ll_files/` and `profiles/` are optional and used for [generating LLM prompts](#optional-generating-prompts-for-running-the-llm-prediction-and-projection-heuristics).

You can monitor the container's progress using:

```bash
$ docker logs hydra-experiments
```

## Understanding the results

### Output Structure

- **`summarized_results/`**: Contains CSV files and figures corresponding to Section 5 of the paper.
- **`prediction_results/`**: Detailed tables used for profile prediction experiments (RQ1, RQ3)
- **`projection_results/`**: Detailed tables used for profile projection experiments (RQ2, RQ4, RQ5)

### Research Questions

**RQ1 and RQ2 (Classic Profile Prediction/Projection Accuracy)**

Results are reported as the average of the precision throughout every experiment (final columns) in the CSV files within `prediction_results/` and `projection_results/` respectively.

**RQ3 and RQ4 (Comparison with LLM-based approaches)**

Due to monetary costs and specific configuration requirements, the full LLM experiment is not included. However, this artifact provides:
- Prompt generation scripts (see "LLM Experiment Setup" section)
- Results that were collected and used in the paper
- Results for a **constrained benchmark subset** (working benchmarks for `LLM_Pred` and `LLM_Proj`)

The reported precision values are averaged over this restricted benchmark set.

**RQ5 (Classic Projection Heuristics over Optimizations)**

Results are stored in the following folders:
- `projection_results/Hash_Matching/Opts/`: Hash-based matching heuristic results
- `projection_results/Hist_Region/Opts/`: Histogram-based matching heuristic results

Each folder contains:
- Individual CSV files for each optimization
- `final_results.csv`: Summary across all heuristics

**RQ6 (Running time)**

Execution times are:
1. Recorded in JSON files, which are retained inside the container
2. Aggregated into the output CSV file on `summarized_results/RQ6.csv`.
3. **Expected behavior**: Random heuristic < LLVM heuristic < Hash-based matching < Histogram-based matching

**Note**: Absolute timing values may vary across hardware, but the relative ordering of heuristics should remain consistent.

# Optional: Generating Prompts for LLM Prediction and Projection Heuristics

**Prerequisite**: You must have mounted the `ll_files/` and `profiles/` directories during the initial experiment run. If you omitted these mounts, you will need to rerun the experiment with these directories mounted.

After running the experiment, you can generate prompts for querying an LLM to perform profile prediction and projection. These prompts are constructed from the generated `.ll` files and corresponding profiles.

The artifact includes a script to automate prompt generation. To use it, start an interactive Docker session with the required directories mounted:

```bash
$ docker run -it --rm \
    -v $(pwd)/ll_files:/app/LL_Files \
    -v $(pwd)/profiles:/app/Profiles \
    -v $(pwd)/prompts:/app/prompts \
    hydra-artifact /bin/bash
```

This command opens an interactive bash shell within the container. The following subsections detail how to generate prompts for LLM-based profile prediction and projection.

## Generating Prompts for LLM Prediction

For LLM-based profile prediction, we generate one prompt per function in a `.ll` file (stored in the mounted `LL_Files/` directory). The generation is handled by the `Experiments/Scripts/gen_llm_pred_prompt.py` script, which requires an output directory parameter (we'll use `prompts/`).

**Example**: Generate profile prediction prompts for the `automotive_bitcount` benchmark, optimized with `-O3`:

```bash
$ python3 Experiments/Scripts/gen_llm_pred_prompt.py \
    --ir_file LL_Files/New/o0/o3/automotive_bitcount.ll \
    --output_dir prompts/prediction/o3/automotive_bitcount
```

**Output**: This command creates:

- Individual prompt files (one per function)
- A JSON file containing all prompts with metadata
- All files are saved to `prompts/prediction/o3/automotive_bitcount/`

You can then provide these prompts to any LLM of your choice to obtain profile prediction results.

## Generating Prompts for LLM Projection

For LLM-based profile projection, we generate one prompt per function that includes:
- The original `-O0` and optimized function's LLVM IR (`.ll` file)
- Profile information for the original version

The required files are located in the mounted directories:
- `.ll` files: `LL_Files/`
- Profile data: `Profiles/`

The generation is handled by `Experiments/Scripts/gen_llm_proj_prompt.py`, which also requires:
1. An output directory (`prompts/`)
2. The optimization level of the optimized function

**Example**: Generate profile projection prompts for the `automotive_bitcount` benchmark when propagating profiles from `-O0` to `-O3`:

```bash
$ python3 Experiments/Scripts/gen_llm_proj_prompt.py \
    --o0_file LL_Files/Old/o0/o3/automotive_bitcount.ll \
    --opt_file LL_Files/New/o0/o3/automotive_bitcount.ll \
    --profile_dir Profiles/o0/o3/automotive_bitcount \
    --output_dir prompts/projection/o0/o3/automotive_bitcount \
    --opt_level o3
```

**Output**: This command creates:

- Individual prompt files (one per function)
- A JSON file containing all prompts with metadata
- All files are saved to `prompts/projection/o0/o3/automotive_bitcount/`

You can then provide these prompts to any LLM of your choice to obtain profile projection results.