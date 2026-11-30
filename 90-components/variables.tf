variable "project" {
  default = "roboshop"
}

variable "environment" {
  default = "dev"
}

variable "zone_id" {
  default = "Z021725625Q0QW58HS52C"
}

variable "domain_name" {
  default = "jkrdigital.store"
}

variable "components" {
  default = {
    user = {
        rule_priority = 20
        app_version = "v4"
    }
    cart = {
        rule_priority = 30
        app_version = "v4"
    }
  }
}