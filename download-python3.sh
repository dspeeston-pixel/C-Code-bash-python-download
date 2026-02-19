#!/bin/bash

# Update package list
sudo apt update

# Install Python 3
sudo apt install -y python3 python3-pip

# Verify installation
python3 --version
pip3 --version