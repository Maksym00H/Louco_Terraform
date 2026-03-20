# Create the kubernetes nodes
resource "hcloud_server" "kube-node" {
  count       = 3
  name        = "kube-node-${count.index + 1}"
  image       = "debian-12"
  server_type = "cx32"
  location    = "nbg1"
  ssh_keys    = ["SSH KEY"]
  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }

  network {
    network_id = hcloud_network.kubernetes-node-network.id
    ip         = "172.16.0.10${count.index + 1}"
  }

  depends_on = [
    hcloud_network_subnet.kubernetes-node-subnet
  ]
}

# Create the jump-server
resource "hcloud_server" "jump-server" {
  name        = "jump-server"
  image       = "debian-12"
  server_type = "cx22"
  location    = "nbg1"
  ssh_keys    = ["SSH KEY"]
  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }


  network {
    network_id = hcloud_network.kubernetes-node-network.id
    ip         = "172.16.0.100"
  }

  depends_on = [
    hcloud_network_subnet.kubernetes-node-subnet
  ]

  provisioner "file" {
    source      = "${path.module}/.ssh/keys/id_rsa"
    destination = "/root/.ssh/id_rsa"
    connection {
      type        = "ssh"
      user        = "root"
      host        = self.ipv4_address
      private_key = file("${path.module}/.ssh/keys/id_rsa")
    }
  }

  provisioner "file" {
    source      = "${path.module}/.ssh/config"
    destination = "/root/.ssh/config"
    connection {
      type        = "ssh"
      user        = "root"
      host        = self.ipv4_address
      private_key = file("${path.module}/.ssh/keys/id_rsa")
    }
  }

  provisioner "remote-exec" {
    inline = [
      "chmod 600 /root/.ssh/id_rsa",
      "chmod 600 /root/.ssh/config"
    ]
    connection {
      type        = "ssh"
      user        = "root"
      host        = self.ipv4_address
      private_key = file("${path.module}/.ssh/keys/id_rsa")
    }
  }
}

# Create the node network
resource "hcloud_network" "kubernetes-node-network" {
  name     = "kubernetes-node-network"
  ip_range = "172.16.0.0/24"
}

# Create the node subnet
resource "hcloud_network_subnet" "kubernetes-node-subnet" {
  type         = "cloud"
  network_id   = hcloud_network.kubernetes-node-network.id
  network_zone = "eu-central"
  ip_range     = "172.16.0.0/24"
}


# Create an ssh-key
resource "hcloud_ssh_key" "default" {
  name       = "SSH KEY"
  public_key = var.SSH_KEY
}

# Firewall: Only allow SSH from specific IPs
resource "hcloud_firewall" "ssh_only" {
  name = "ssh-only"

  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "212.125.21.181/32", # Your IP address
      "159.146.53.235/32", # Your team mate's IP address
    ]
    description = "Allow SSH from specific IPs"
  }
}

# Sunuculara firewall ekle
resource "hcloud_firewall_attachment" "jump_server_fw" {
  firewall_id = hcloud_firewall.ssh_only.id
  server_ids  = [hcloud_server.jump-server.id]
}

resource "hcloud_firewall_attachment" "kube_nodes_fw" {
  firewall_id = hcloud_firewall.ssh_only.id
  server_ids  = [for node in hcloud_server.kube-node : node.id]
}
