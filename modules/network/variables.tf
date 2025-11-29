variable "project_name" {
  type        = string
  description = "Project name prefix for resources"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, stage, prod)"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "address_space" {
  type        = list(string)
  description = "VNet address space"
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  description = "Subnets with address prefixes"
}

variable "enable_udr" {
  type        = bool
  description = "Enable UDR for private subnets"
  default     = true
}

variable "nsg_rules" {
  type = map(list(object({
    name      = string
    priority  = number
    direction = string
    access    = string
    protocol  = string
    source    = string
    port      = string
  })))

  default = {
    public1 = [
      { name = "Allow-HTTP",  priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source = "Internet", port = "80" },
      { name = "Allow-HTTPS", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source = "Internet", port = "443" },
      { name = "Allow-LB",    priority = 120, direction = "Inbound", access = "Allow", protocol = "*",   source = "AzureLoadBalancer", port = "*" }
    ]

    public2 = [
      { name = "Allow-Internet", priority = 100, direction = "Outbound", access = "Allow", protocol = "*", source = "*", port = "*" }
    ]

    aks = [
      { name = "Allow-LB-Probes",   priority = 100, direction = "Inbound", access = "Allow", protocol = "*", source = "AzureLoadBalancer", port = "*" },
      { name = "Allow-API-Server",  priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source = "AzureCloud", port = "443" },
      { name = "Allow-DB",          priority = 120, direction = "Outbound", access = "Allow", protocol = "Tcp", source = "*", port = "3306" },
      { name = "Allow-KeyVault",    priority = 130, direction = "Outbound", access = "Allow", protocol = "Tcp", source = "*", port = "443" }
    ]

    database = [
      { name = "Allow-AKS-MySQL", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source = "10.0.2.0/24", port = "3306" }
    ]
  }
}
