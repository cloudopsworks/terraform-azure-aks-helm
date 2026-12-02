# AKS Helm application deployment

This is the Azure Kubernetes target for CloudOps Works Blueprints. Use this
additive submodule (`//modules/blueprint`); legacy consumers of the repository's
root module are unchanged.

Blueprint generates Kubernetes and Helm provider configuration and supplies an
Entra-authenticated AKS user context, not AKS admin credentials. Authorize the
deployment principal for the namespace and all kinds the chart operates on.
If `create_namespace` is true the state owns that namespace and deletes it on
destroy; never select it for a namespace shared with other releases. Set it to
false for an externally managed namespace.

Supply an immutable chart version for remote charts and the absolute paths of
values files. For a built image, `artifact.image` must be a digest-qualified OCI
reference. The module writes the repository and digest to distinct Helm value
paths (defaults `image.repository` and `image.digest`); make sure your chart
renders `repository@sha256:…`. Without an image the chart selects its own image.
A chart can explicitly accept the supplied release version at `image_tag_key`
instead when no image is provided. Release changes are atomic and wait for jobs.

Blueprint needs neither built images nor values files for a saved destroy plan.
It uses `artifact = { destroy = true }` only in Terraform destroy mode.
See [the scaffold input template](.boilerplate/inputs.yaml) for each setting.
