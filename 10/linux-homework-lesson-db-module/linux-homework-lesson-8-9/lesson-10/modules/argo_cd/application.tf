resource "helm_release" "argocd_apps" {
  name      = "argocd-apps"
  namespace = "argocd"
  chart     = "${path.module}/charts"

  values = [
    file("${path.module}/charts/values.yaml")
  ]

  depends_on = [
    helm_release.argocd
  ]
}