resource "digitalocean_vpc_nat_gateway" "vpc-nat-gateway" {
  name   = "pve${var.prefix}"
  type   = "PUBLIC"
  region = var.region
  size   = "1"
  vpcs {
    vpc_uuid = digitalocean_vpc.vpc.id
  }
  udp_timeout_seconds  = 30
  icmp_timeout_seconds = 30
  tcp_timeout_seconds  = 30
}

output "nat_gateway_ip" {
  value = one(flatten(digitalocean_vpc_nat_gateway.vpc-nat-gateway.egresses[*].public_gateways[*].ipv4))
}
