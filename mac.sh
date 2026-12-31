#!/bin/zsh -e

# this script should not be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. This script configures your zshrc file."
  exit
fi


/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install -y autossh

curl -LsSf https://astral.sh/uv/install.sh | sh


echo '

function venv {
    local NAME=$1
    local VERSION=$2

    if [ -z "$NAME" ]; then
        echo "Please pass a name for your venv."
    else
        if [ -z "$VERSION" ]; then
            uv venv ~/venv/$NAME
        else
            uv venv --python $VERSION ~/venv/$NAME
        fi
    fi
}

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
            alias notebook="jupyter notebook --ip=0.0.0.0 --no-browser &"
            PS1="($NAME) \[\e[166;33;82m\e[1m\]\w\[\e[m\]\\$ "
        fi
    fi
}
' >> ~/.zshrc
