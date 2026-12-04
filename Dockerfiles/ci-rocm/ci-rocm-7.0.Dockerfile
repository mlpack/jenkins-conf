FROM rocm/dev-ubuntu-24.04:7.0

LABEL maintainer="marcus@urgs.org"

## For apt to be noninteractive.
ENV DEBIAN_FRONTEND noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN true

RUN truncate -s0 /tmp/preseed.cfg; \
    echo "tzdata tzdata/Areas select Europe" >> /tmp/preseed.cfg; \
    echo "tzdata tzdata/Zones/Europe select Berlin" >> /tmp/preseed.cfg; \
    debconf-set-selections /tmp/preseed.cfg && \
    rm -f /etc/timezone /etc/localtime

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends wget gnupg ca-certificates && \
    wget -qO - https://packages.lunarg.com/lunarg-signing-key-pub.asc | gpg --dearmor -o /etc/apt/trusted.gpg.d/lunarg.gpg && \
    wget -qO /etc/apt/sources.list.d/lunarg-vulkan-noble.list https://packages.lunarg.com/vulkan/lunarg-vulkan-noble.list && \
    apt-get update -qq && \
    apt-get install -y --no-install-recommends \
    cmake \
    gcc \
    g++ \
    git \
    make \
    libarmadillo-dev \
    build-essential \
    rocm-opencl-runtime \
    rocm-opencl-dev \
    hipblas-dev \
    rocblas-dev \
    ocl-icd-libopencl1 \
    opencl-headers \
    clinfo \
    libclblas-dev \
    libclblast-dev \
    mesa-vulkan-drivers \
    vulkan-sdk \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -ms /bin/bash jenkins && \
    groupadd -g 991 render-host && \
    usermod -aG video,render-host jenkins

# Setup environment.
ENV PATH="/opt/rocm/bin:$PATH"
ENV LD_LIBRARY_PATH="/opt/rocm/lib:$LD_LIBRARY_PATH"
ENV CPLUS_INCLUDE_PATH="/opt/rocm/include:$CPLUS_INCLUDE_PATH"
ENV HIP_PLATFORM amd
ENV AMDGPU_TARGETS gfx1100

USER jenkins
WORKDIR /home/jenkins
CMD /bin/bash
