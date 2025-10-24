# Dockerfile
FROM ubuntu:24.04

# -----------------------------
# 1️⃣ Environment Configuration
# -----------------------------
ENV DEBIAN_FRONTEND=noninteractive
ENV USER=dave
ENV PASSWORD=1234
ENV HOSTNAME=guidasworldtech
ENV TZ=Etc/UTC

# Set hostname
RUN echo "$HOSTNAME" > /etc/hostname

# -----------------------------
# 2️⃣ Base System & User Setup
# -----------------------------
RUN apt-get update && \
    apt-get install -y sudo vim nano bash-completion zsh iproute2 nginx git python3 python3-pip openssh-server \
                       curl wget htop net-tools iputils-ping less && \
    # Create user and set password
    useradd -m -s /bin/bash "$USER" && \
    echo "$USER:$PASSWORD" | chpasswd && \
    # Add user to sudoers
    usermod -aG sudo "$USER" && \
    echo "$USER ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# -----------------------------
# 3️⃣ Permissions for Persistence
# -----------------------------
# Fix ownership for home folder to avoid permission issues with bind mounts
RUN chown -R "$USER:$USER" /home/"$USER"

# -----------------------------
# 4️⃣ Switch to Non-Root User
# -----------------------------
USER $USER
WORKDIR /home/$USER

# -----------------------------
# 5️⃣ Shell Customization
# -----------------------------
RUN echo 'PS1="\u@\h:\w\$ "' >> ~/.bashrc && \
    echo 'source /etc/bash_completion' >> ~/.bashrc && \
    echo 'alias ll="ls -alF --color=auto"' >> ~/.bashrc && \
    echo 'alias ..="cd .."' >> ~/.bashrc && \
    echo 'alias update="sudo apt update && sudo apt upgrade -y"' >> ~/.bashrc && \
    echo 'export PATH=$PATH:~/.local/bin' >> ~/.bashrc

# -----------------------------
# 6️⃣ Default Command
# -----------------------------
# -----------------------------
# 6️⃣ Default Command
# -----------------------------
RUN sudo ssh-keygen -A
CMD sudo service ssh start && bash