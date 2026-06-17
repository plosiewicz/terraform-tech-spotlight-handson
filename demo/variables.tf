variable "project" {
  type        = string
  description = "GCP project ID. Leave blank in Cloud Shell to use the active project (GOOGLE_CLOUD_PROJECT)."
  default     = ""
}

variable "location" {
  type        = string
  description = "Region for BOTH the GCS bucket and the BigQuery dataset (free-tier eligible + external-table colocation)."
  default     = "us-central1"
}
