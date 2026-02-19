#!/bin/bash

#############################################################################
# Python 3 Download and Installation Script for Linux Chromebook
# This script automates Python 3 installation with error handling
#############################################################################

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

#############################################################################
# Check if running on Linux
#############################################################################
check_os() {
    print_status "Checking operating system..."
    if [[ ! "$OSTYPE" =~ ^linux ]]; then
        print_error "This script only works on Linux systems"
        exit 1
    fi
    print_success "Running on Linux"
}

#############################################################################
# Check if already installed
#############################################################################
check_python_installed() {
    print_status "Checking if Python 3 is already installed..."
    if command -v python3 &> /dev/null; then
        local version=$(python3 --version 2>&1 | awk '{print $2}')
        print_warning "Python 3 is already installed (Version: $version)"
        return 0
    fi
    return 1
}

#############################################################################
# Check for sudo privileges
#############################################################################
check_sudo() {
    print_status "Checking for sudo privileges..."
    if ! sudo -n true 2>/dev/null; then
        print_error "This script requires sudo privileges. Please enter your password."
        sudo -v || {
            print_error "Failed to obtain sudo privileges"
            exit 1
        }
    fi
    print_success "Sudo privileges verified"
}

#############################################################################
# Update package manager
#############################################################################
update_packages() {
    print_status "Updating package manager..."
    sudo apt update -y || {
        print_error "Failed to update package manager"
        exit 1
    }
    print_success "Package manager updated"
}

#############################################################################
# Install Python 3
#############################################################################
install_python3() {
    print_status "Installing Python 3 and pip3..."
    sudo apt install -y python3 python3-pip python3-venv || {
        print_error "Failed to install Python 3"
        exit 1
    }
    print_success "Python 3 and pip3 installed successfully"
}

#############################################################################
# Install development tools (optional but recommended)
#############################################################################
install_dev_tools() {
    print_status "Installing Python development tools..."
    sudo apt install -y python3-dev build-essential || {
        print_warning "Failed to install some development tools, continuing..."
    }
    print_success "Development tools installation completed"
}

#############################################################################
# Verify installation
#############################################################################
verify_installation() {
    print_status "Verifying installation..."
    
    # Check Python 3
    if command -v python3 &> /dev/null; then
        local py_version=$(python3 --version 2>&1)
        print_success "$py_version installed"
    else
        print_error "Python 3 installation verification failed"
        exit 1
    fi
    
    # Check pip3
    if command -v pip3 &> /dev/null; then
        local pip_version=$(pip3 --version 2>&1)
        print_success "$pip_version installed"
    else
        print_error "pip3 installation verification failed"
        exit 1
    fi
    
    # Check Python virtual environment
    if python3 -m venv --help &> /dev/null; then
        print_success "Python virtual environment support available"
    else
        print_warning "Python virtual environment not available"
    fi
}

#############################################################################
# Display system information
#############################################################################
display_system_info() {
    print_status "System Information:"
    echo "  OS: $(uname -s)"
    echo "  Kernel: $(uname -r)"
    echo "  Architecture: $(uname -m)"
    echo "  Processor: $(nproc) cores"
}

#############################################################################
# Main installation process
#############################################################################
main() {
    clear
    echo -e "${BLUE}"
    echo "=========================================="
    echo "Python 3 Installation Script"
    echo "For Linux Chromebook"
    echo "=========================================="
    echo -e "${NC}"
    
    display_system_info
    
    check_os
    
    # Check if already installed
    if check_python_installed; then
        read -p "Python 3 is already installed. Do you want to continue? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Installation cancelled"
            exit 0
        fi
    fi
    
    check_sudo
    update_packages
    install_python3
    install_dev_tools
    verify_installation
    
    echo ""
    echo -e "${GREEN}=========================================="
    echo "Installation Completed Successfully!"
    echo "==========================================${NC}"
    echo ""
    print_status "You can now use Python 3 with the following commands:"
    echo "  - python3 [script.py]  : Run a Python script"
    echo "  - pip3 install [package]: Install packages"
    echo "  - python3 -m venv [dir]: Create virtual environment"
    echo ""
}

# Run main function
main "$@"
