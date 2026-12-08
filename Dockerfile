# Use Ubuntu 22.04 LTS as the base image
FROM ubuntu:22.04

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Set versions
ARG FLUTTER_VERSION="3.13.1"
ARG GRADLE_VERSION="7.6"
ARG ANDROID_SDK_VERSION="34"
ARG BUILD_TOOLS_VERSION="34.0.0"
ARG CMDLINE_TOOLS_VERSION="11076708"

# Environment variables
ENV JAVA_HOME="/usr/lib/jvm/java-17-openjdk-amd64"
ENV GRADLE_HOME="/opt/gradle/gradle-${GRADLE_VERSION}"
ENV ANDROID_HOME="/opt/android-sdk"
ENV ANDROID_SDK_ROOT="${ANDROID_HOME}"
ENV FLUTTER_HOME="/opt/flutter"
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${GRADLE_HOME}/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${PATH}"

# 1. Install system dependencies and OpenJDK 17
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    ca-certificates \
    openjdk-17-jdk \
    && rm -rf /var/lib/apt/lists/*

# 2. Install Gradle 7.6
RUN mkdir -p /opt/gradle && \
    curl -fL -o gradle.zip "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" && \
    unzip -q gradle.zip -d /opt/gradle && \
    rm gradle.zip

# 3. Install Android SDK Command-Line Tools
RUN mkdir -p ${ANDROID_HOME}/cmdline-tools && \
    curl -fL -o cmdline-tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip" && \
    unzip -q cmdline-tools.zip -d ${ANDROID_HOME}/cmdline-tools && \
    mv ${ANDROID_HOME}/cmdline-tools/cmdline-tools ${ANDROID_HOME}/cmdline-tools/latest && \
    rm cmdline-tools.zip

# 4. Accept licenses and install Android SDK 30 packages
RUN yes | sdkmanager --licenses > /dev/null && \
    sdkmanager --update && \
    sdkmanager \
    "platform-tools" \
    "platforms;android-${ANDROID_SDK_VERSION}" \
    "build-tools;${BUILD_TOOLS_VERSION}"

# 5. Install Flutter 3.13.1
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git ${FLUTTER_HOME} && \
    git config --system --add safe.directory ${FLUTTER_HOME}

# 6. Pre-download Flutter artifacts and verify setup
RUN flutter config --no-analytics && \
    flutter precache --android && \
    flutter doctor -v && \
    gradle -v

# Set working directory for your project
WORKDIR /app

CMD ["bash"]