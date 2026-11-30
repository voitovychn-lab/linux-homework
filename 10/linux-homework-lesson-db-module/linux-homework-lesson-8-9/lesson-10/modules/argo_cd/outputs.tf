output "argocd_namespace" {
  value = helm_release.argocd.namespace
}

output "argocd_url" {
  value = "http://localhost:8081"
}

output "argocd_admin_password_command" {
  value = "kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}'"
}