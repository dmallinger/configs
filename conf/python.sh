#!/bin/bash -e

# this script must be run as root
if [ "$EUID" -ne 0 ]
  then echo "Please re-run as root (i.e. sudo [this script].sh)."
  exit
fi

# install uv
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR="/usr/local/bin" sh

# Give all users a few handy aliases.  Examples with clarification below.
#
# `venv base` will make a new virtual environment named "base" with the default python.
# `venv base 3.12` will make a new virtual environment named base with python==3.12.
#
# `activate base` will run the activation script for the venv named base as well as
# add the shortcut `notebook` which runs a notebook in the current venv.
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
' >> /etc/bash.bashrc

echo "
Complete.

You will now need to restart the shell to enable uv."
