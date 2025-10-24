variable "resource_group_name_Source" {
  description = "name of the Resource group for Source RG"
  type        = string
  default     = "SOURCE-ASR-RG"
}

variable "location_source" {
  description = "location "
  type        = string
  default     = "centralindia"
}

variable "resource_group_name_Target" {
  description = "name of the Resource group for Target RG"
  type        = string
  default     = "Target-ASR-RG"
}

variable "location_Target" {
  description = "location "
  type        = string
  default     = "southindia"
}

