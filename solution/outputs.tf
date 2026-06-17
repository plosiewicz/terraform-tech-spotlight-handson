# Terraform Tech Spotlight — Hands-On Starter Outputs
# Surfaces the build-and-reveal URLs and the punchline query (HAND-06).
# After terraform apply, paste the URLs into your browser and run the punchline query
# in the BigQuery console to see your hot sauce data.

output "bucket_name" {
  description = "Name of the GCS bucket holding the hot-sauces CSV."
  value       = google_storage_bucket.demo.name
}

output "dataset_id" {
  description = "BigQuery dataset ID."
  value       = google_bigquery_dataset.demo.dataset_id
}

output "table_id" {
  description = "BigQuery table ID (external table over the GCS CSV)."
  value       = google_bigquery_table.sauces.table_id
}

output "bucket_console_url" {
  description = "Direct link to the GCS bucket in the Cloud Console."
  value       = "https://console.cloud.google.com/storage/browser/${google_storage_bucket.demo.name}?project=${local.project_id}"
}

output "bigquery_console_url" {
  description = "Direct link to the BigQuery dataset in the Cloud Console."
  value       = "https://console.cloud.google.com/bigquery?project=${local.project_id}&d=${google_bigquery_dataset.demo.dataset_id}&p=${local.project_id}&page=dataset"
}

# Paste this verbatim into the BigQuery console to reveal the hottest sauce.
output "run_this_query" {
  description = "Punchline query — paste into the BigQuery console to find the hottest sauce."
  value       = "SELECT name, scoville FROM `${local.project_id}.${local.dataset_id}.${local.table_id}` ORDER BY scoville DESC LIMIT 1"
}
