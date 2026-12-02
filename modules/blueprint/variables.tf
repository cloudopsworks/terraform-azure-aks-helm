##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

variable "release_name" {
  description = "Stable release name scoped to this Terraform state."
  type        = string
  validation {
    condition     = length(trimspace(var.release_name)) > 0
    error_message = "release_name must not be empty."
  }
}

variable "artifact" {
  description = "Prepared deployment inputs. Paths are absolute, and image references use a sha256 digest. Set destroy only for a destroy plan."
  type = object({
    image        = optional(string)
    package_path = optional(string)
    static_dir   = optional(string)
    openapi_path = optional(string)
    version      = optional(string)
    destroy      = optional(bool, false)
  })
  default = {}
}

variable "settings" {
  description = "Chart, values, and namespace. The caller supplies Kubernetes and Helm provider authentication."
  type = object({
    namespace            = string
    create_namespace     = optional(bool, false)
    cluster_name         = string
    chart                = string
    chart_version        = optional(string)
    chart_repository     = optional(string)
    values_files         = optional(list(string), [])
    values_overrides     = optional(map(string), {})
    image_repository_key = optional(string, "image.repository")
    image_digest_key     = optional(string, "image.digest")
    image_tag_key        = optional(string)
  })
}
