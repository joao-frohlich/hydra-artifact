################################################# Image #############################################
FROM ubuntu:24.04

############################################# Date and Time #########################################
ENV TZ="America/Sao_Paulo"
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
    && rm -rf /var/lib/apt/lists/* 

RUN apt-get update -y && apt-get install -y locales curl wget tar sudo git apt-utils \
    && localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8

ENV LANG=en_US.utf8

############################################# DEPENDENCIES ##########################################
RUN apt-get install -y build-essential \
                       clang-18 \
                       lld-18 \
                       llvm-18-dev \
                       libllvm18 \
                       libllvmlibc-18-dev \
                       cmake \
                       make \
                       libz-dev \
                       libzstd-dev \
                       bc

RUN mkdir -p /usr/local/lib/cmake
RUN ln -s /usr/lib/llvm-18/ /usr/local/lib/llvm
RUN ln -s /usr/include/llvm-18 /usr/local/include/llvm
RUN ln -s /usr/local/lib/llvm/cmake /usr/local/lib/cmake/llvm
RUN ln -s /usr/bin/clang-18 /usr/local/bin/clang
RUN ln -s /usr/bin/opt-18 /usr/local/bin/opt
RUN ln -s /usr/bin/llvm-dis-18 /usr/local/bin/llvm-dis
RUN ln -s /usr/bin/llvm-link-18 /usr/local/bin/llvm-link

########################################### INSTALL NISSE ###########################################

# WORKDIR /
# ENTRYPOINT ["/bin/bash"]

RUN cd $HOME && git clone --depth 1 https://github.com/lac-dcc/Nisse.git
WORKDIR /root/Nisse
RUN mkdir -p build
RUN cmake -DLLVM_INSTALL_DIR=/usr/local -G "Unix Makefiles" -S . -B build
RUN cmake --build build

########################################### COPY ARTIFACT ###########################################
RUN cd $HOME && git clone --depth 1 https://github.com/lac-dcc/hydra.git
WORKDIR /root/hydra
RUN mkdir -p build
RUN cmake -G "Unix Makefiles" -S . -B build
RUN cmake --build build
# RUN rm -rf Experiments/Ground_Truth/JSON_Files

RUN echo "export BASE_DIR=\"/root/hydra\"\nexport NISSE_SOURCE_DIR=\"/root/Nisse\"" > .env
# ENV BASE_DIR="/root/hydra"
# ENV NISSE_SOURCE_DIR="/root/Nisse"
# COPY nisse_all.sh /root/hydra/Experiments/Ground_Truth/Scripts/nisse_all.sh
# COPY config.sh /root/hydra/Benchmark_Scripts/config.sh
# RUN chmod +x Experiments/Ground_Truth/Scripts/run.sh
# RUN bash "Experiments/Ground_Truth/Scripts/run.sh" --exp-name="Flags/o0" --opt-flag="disable-O0-optnone" --passes=""
RUN bash "run_experiments.sh"

############################################ SET WORKDIR ###########################################
WORKDIR /root/hydra
ENTRYPOINT ["/bin/bash"]
