##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

locals {
  image_parts = var.artifact.destroy ? [] : try(regex("^([^@]+)@(sha256:[a-f0-9]{64})$", var.artifact.image), [])
  image_values = length(local.image_parts) == 2 ? {
    (var.settings.image_repository_key) = local.image_parts[0]
    (var.settings.image_digest_key)     = local.image_parts[1]
    } : (
    var.settings.image_tag_key != null && var.artifact.version != null ? {
      (coalesce(var.settings.image_tag_key, "image.tag")) = var.artifact.version
    } : {}
  )
  overrides = merge(var.settings.values_overrides, local.image_values)
}

resource "kubernetes_namespace_v1" "release" {
  count = var.settings.create_namespace ? 1 : 0
  metadata {
    name = var.settings.namespace
  }
}

resource "helm_release" "release" {
  name            = var.release_name
  namespace       = var.settings.create_namespace ? kubernetes_namespace_v1.release[0].metadata[0].name : var.settings.namespace
  chart           = var.settings.chart
  repository      = var.settings.chart_repository
  version         = var.settings.chart_version
  atomic          = true
  cleanup_on_fail = true
  wait            = true
  wait_for_jobs   = true
  values          = var.artifact.destroy ? [] : [for path in var.settings.values_files : file(path)]
  set = [
    for key, value in local.overrides : {
      name  = key
      value = value
      type  = "string"
    }
  ]

  lifecycle {
    precondition {
      condition     = !var.artifact.destroy
      error_message = "artifact.destroy is only valid for a Terraform destroy plan, not for normal changes."
    }
    precondition {
      condition     = var.artifact.image == null || length(local.image_parts) == 2
      error_message = "A configured image must be pinned to a sha256 digest. Leave image unset only when the chart owns the image selection."
    }
    precondition {
      condition     = var.settings.image_repository_key != var.settings.image_digest_key
      error_message = "The chart repository and digest value paths must be distinct."
    }
  }
}
