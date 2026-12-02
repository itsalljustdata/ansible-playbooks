# Ansible Playbooks

Playbooks for configuring an OCI VM after cloud-init bootstrap.

## Requirements

- Ansible 2.15 or later
- Python 3.9 or later on the target
- A non-root SSH/user account with passwordless sudo for privileged tasks
- `requirements.yml` for collection dependencies

Install dependencies:

```bash
ansible-galaxy collection install -r requirements.yml
```

Run playbooks from this directory:

```bash
ansible-playbook -i localhost, -c local <playbook>.yml
```

## Playbooks

- `cloudflared.yml` — installs Cloudflared and optionally installs the systemd tunnel service
- `configure-locale.yml` — generates and sets a parameter-based UTF-8 system locale
- `docker.yml` — installs Docker and adds a user to the Docker group
- `docker-locations.yml` - updates Docker folders to mounted block volume location
- `mount-block-volumes.yml` — starts block-volume automount units and waits for mount paths
- `netbird.yml` — enrolls the machine in NetBird using a setup key
- `pangolin.yml` — deploys Pangolin, Gerbil, and Traefik with Docker Compose
- `ssh-configure.yml` — configures SSH listening ports and authorized keys
- `ssh-firewall-ufw.yml` — installs and configures UFW for SSH access
- `zsh.yml` — installs Zsh and Oh My Zsh for a target user

## Common Variables

Pass values with `-e` JSON or as environment-backed variables:

```bash
ansible-playbook -i localhost, -c local ssh-configure.yml \
  -e '{"ssh_port":1755,"ssh_user":"badger","ssh_authorized_keys":["ssh-ed25519 ..."]}'

ansible-playbook -i localhost, -c local ssh-firewall-ufw.yml \
  -e '{"ssh_port":1755,"extra_ssh_ports":[]}'

ansible-playbook -i localhost, -c local mount-block-volumes.yml \
  -e '{"mountpoints":["/mnt/data"]}'

NETBIRD_SETUP_KEY='replace-me' ansible-playbook -i localhost, -c local netbird.yml
```

## NetBird

The NetBird play uses `netbird_setup_key` or the `NETBIRD_SETUP_KEY` environment variable. It does not create setup keys on the NetBird tenant. Create or retrieve the setup key through NetBird first.

## Pangolin

Run Pangolin with a mandatory dashboard domain, secret, and ACME email:

```bash
ansible-playbook -i localhost, -c local pangolin.yml \
  -e '{
    "pangolin_dashboard_url":"https://pangolin.example.com",
    "pangolin_base_domain":"example.com",
    "pangolin_secret":"replace-with-a-long-random-secret",
    "pangolin_admin_email":"admin@example.com",
    "pangolin_deploy_user":"badger",
    "pangolin_install_dir":"/opt/pangolin"
  }'
```

The play writes Docker Compose, Pangolin, and Traefik configuration below `pangolin_install_dir` and starts the stack. It also requires ports `80/TCP`, `443/TCP`, and `51820/UDP` to be reachable.

## Security

- Never commit real setup keys, API tokens, passwords, or private keys.
- The setup-key and tunnel-token JSON files should be mode `0600` and owned by the target user.
- Review play output before sharing logs; setup keys are live credentials.

