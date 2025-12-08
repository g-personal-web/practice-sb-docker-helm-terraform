output "release_name" {
  value       = helm_release.startup.name
  description = "The Helm release name created by Terraform"
}

output "chart_status" {
  value       = helm_release.startup.status
  description = "Status of the Helm release"
}
