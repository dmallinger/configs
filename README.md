# Configs 

### Contains various scripts for convenience installation and configuration of desktops
Primary scripts: 

1. `ubuntu.sh`: Configure an Ubuntu desktop as a development server
1. `mac.sh`: Configure a Mac desktop for client work


Configuration scripts (currently all Ubuntu focused):

1. `conf/ai.sh`: Local LLM setup and tooling, including Ollama, Open WebUI, and ComfyUI. `python.sh` must be run first!
1. `conf/apps.sh`: Installation of apps used frequently
1. `conf/python.sh`: System-wide Python setup with uv.
1. `conf/samba.sh`: Sets up an SMB mount for the active user, pointing to their home directory.
    * Note: SMB is only allowed from the localhost and requires an SSH tunnel remotely (port 445)
1. `conf/security.sh`: Improves machine security with:
	1. User restrictions (e.g. sudo to su)
	1. 2FA for remote logins and sudo access
	1. Brute force detection and blocking
1. `conf/ssh.sh`: Enables SSH
