#!/bin/bash -e

# this script must be run as root
if [ "$EUID" -ne 0 ]
  then echo "Please re-run as root (i.e. sudo [this script].sh)."
  exit
fi


# Start by updating
apt update -y
apt upgrade -y

# Ubuntu desktop doesn't include SSH by default
apt install -y openssh-server
