resource "digitalocean_droplet" "pdm" {
  image  = "debian-13-x64"
  name   = "pdm"
  region = "nyc3"
  size   = "s-4vcpu-8gb"
  ssh_keys = [
    data.digitalocean_ssh_key.ondrejsika.id,
  ]
  user_data = <<-EOF
  #cloud-config
  ssh_pwauth: yes
  password: asdfasdf2020
  chpasswd:
    expire: false
  runcmd:
  - |
    curl -fsSL https://raw.githubusercontent.com/sikalabs/slu/master/install.sh | sudo sh
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/proxmox-archive-keyring.gpg] http://download.proxmox.com/debian/pdm trixie pdm-no-subscription" > /etc/apt/sources.list.d/pve-install-repo.list
    wget https://enterprise.proxmox.com/debian/proxmox-archive-keyring-trixie.gpg -O /usr/share/keyrings/proxmox-archive-keyring.gpg
    apt update
    # Auto-detect the boot disk and pre-seed grub
    BOOT_DISK=$(lsblk -ndo pkname $(findmnt -n -o SOURCE /) 2>/dev/null || echo "sda")
    echo "grub-pc grub-pc/install_devices multiselect /dev/$BOOT_DISK" | debconf-set-selections
    echo 'grub-pc grub-pc/install_devices_empty boolean true' | debconf-set-selections
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' full-upgrade
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' install proxmox-default-kernel
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' install postfix open-iscsi
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' install ifupdown2
    rm /tmp/.ifupdown2-first-install
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' install -f
    DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' install proxmox-datacenter-manager proxmox-datacenter-manager-ui
    apt remove -y os-prober
  EOF
}


resource "cloudflare_record" "pdm" {
  zone_id = var.cloudflare_zone_id
  name    = "pdm"
  value   = digitalocean_droplet.pdm.ipv4_address
  type    = "A"
  proxied = false
}
