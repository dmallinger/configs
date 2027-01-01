#!/bin/zsh -e

# this script should not be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. This script configures your zshrc file."
  exit
fi

# Install Homebrew and then helpful packages both for command line and GUI
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)" # make `brew` available
brew install -y git gh autossh parallel wget vim
brew install -y --cask google-chrome zoom visual-studio-code vlc claude keepassxc yubico-authenticator

# Install UV, the Python env manager
curl -LsSf https://astral.sh/uv/install.sh | sh
source $HOME/.local/bin/env # make uv available

# Helpful aliases
echo '
alias ll="ls -l"
alias la="ls -al"
' >> ~/.zshrc

# Helpful functions for working with UV
echo '
# Create a new UV virtual environment
# Example usage: venv base
# With a python version: venv base 3.12
# List all current venvs: venv -l
function venv {
    local NAME=$1
    local VERSION=$2

    if [ "$NAME" = "-l" ]; then
        if [ -d ~/venv ]; then
            command ls -1 ~/venv
        else
            echo "No venvs found: ~/venv does not exist."
        fi
    elif [ -z "$NAME" ]; then
        echo "Please pass a name for your venv, or -l to list existing ones."
    elif [ -z "$VERSION" ]; then
        uv venv ~/venv/"$NAME"
    else
        uv venv --python "$VERSION" ~/venv/"$NAME"
    fi
}

# Activate an existing UV virtual environment
# Example usage: activate base
function activate {
    local NAME=$1
    
    if [ -z "$NAME" ]; then
        echo "Please pass the name of your venv."
    else
        local ACTIVATE_FILE=~/venv/$NAME/bin/activate
        if [ ! -f $ACTIVATE_FILE ]; then
            echo "Could not find activate file: $ACTIVATE_FILE"
        else
            deactivate || echo "[INFO] No active venv to deactivate"
            source $ACTIVATE_FILE
            alias notebook="jupyter notebook --ip=127.0.0.1 --no-browser"
            PS1="($NAME) \[\e[166;33;82m\e[1m\]\w\[\e[m\]\\$ "
        fi
    fi
}
' >> ~/.zshrc


# Helpful functions for Mac working in general
echo '
# Generate Password
# Takes a parameter (default 20) and returns a random password
# of that length with easy to delineate characters.
function gen_pass {
  local length=$1
  if [ -z "$length" ]; then
    length=20
  fi
  echo $(cat /dev/urandom | LC_ALL=C tr -dc '\''a-hj-kp-tw-yAE-HJ-KP-RT-Y2-69!@#&?+='\'' | fold -$length | head -1)
}

# Tunnel to host 
# Takes parameters by order and then opens an SSH tunnel that allows
# you to open notebooks and other services on the remote server locally.
#
# Example usage: `ssh_tunnel hostname 22 8888 8888`
function ssh_tunnel {
  ssh -p $2 -N -f -L localhost:${4}:localhost:$3 $1
}
' >> ~/.zshrc
