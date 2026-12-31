# Scripts

### Contains various scripts for convenience
Primary scripts: 

1. `config.sh`: Runs all configuration scripts
1. `utils.sh`: Helper functions, including an SSH tunnel helper.


Configuration scripts:

1. `conf/setup.sh`: Inititalization of desktop to ensure updates, etc.
1. `conf/ssh.sh`: Enables SSH
1. `conf/security.sh`: Improves machine security with:
	1. User restrictions (e.g. sudo to su)
	1. 2FA for remote logins and sudo access
	1. Brute force detection and blocking
1. `conf/python.sh`: System-wide Python setup with uv.
1. `conf/ai.sh`: Local LLM setup and tooling, including Ollama, Open WebUI, and ComfyUI. `python.sh` must be run first!
1. `conf/ddns.sh`: Helper for updating DDNS with Dynu
1. `conf/samba.sh`: Sets up an SMB mount for the active user, pointing to their home directory.
    * Note: SMB is only allowed from the localhost and requires an SSH tunnel remotely (port 445)
