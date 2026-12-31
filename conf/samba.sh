#!/bin/bash -e

# this script should not be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. It will configure your personal setup."
  exit
fi

# install Samba
sudo apt update -y
sudo apt install -y samba smbclient

# we add the custom first line to /etc/samba/smb.conf that says
# custom Samba is defined.  this allows us to check if the config
# has already been updated by this script.  If so, we only allow
# adding new users!
if grep -qxF "# CUSTOM_SAMBA_IS_DEFINED" /etc/samba/smb.conf; then
  # If smb.conf was already updated and this user's default SMB is already
  # defined, then stop.
  if grep -qxF "[$USER]" /etc/samba/smb.conf; then
    echo "User SMB already configured. Please update manually."
    exit
  # If smb.conf was already updated but this user's default SMB is not
  # setup, then we can add them.
  else
    echo "
[$USER]
  path = $HOME
  valid users = $USER
  read only = no
  create mask = 0644
  directory mask = 0755
    " | sudo tee /etc/samba/smb.conf >/dev/null
  fi
# The smb.conf file was not updated yet. Do that now, which means adding
# global constraints and the specific user.
#
# Global configs disallow guest and only allow connections from the local
# machine.  Because only local machine access is allowed, SSH tunnels are
# required to mount any SMB definition.
#
# User config defines the SMB mount as the username (smb://localhost:port/$USER).
# It also defines the mount location as the user's home directory. Any other setup
# will require manual changes after execution of this script.
else
  echo "# CUSTOM_SAMBA_IS_DEFINED
  
[global]
  server role = standalone server
  map to guest = never
  interfaces = lo
  bind interfaces only = yes
  hosts allow = 127.0.0.1 ::1
  smb ports = 445
  disable netbios = yes
  vfs objects = catia fruit streams_xattr
  fruit:metadata = stream

[$USER]
  path = $HOME
  valid users = $USER
  read only = no
  create mask = 0644
  directory mask = 0755
  " | sudo tee /etc/samba/smb.conf >/dev/null
fi

# If we are here, the user was either added to an existing smb.conf file or
# it was a full update. Either way, a password is required.
echo "You will need to set a Samba password.  Easiest option is to make it your login password..."
sudo smbpasswd -a $USER

# Setup the appropriate services.
sudo systemctl enable smbd
sudo systemctl restart smbd
sudo systemctl disable --now nmbd

