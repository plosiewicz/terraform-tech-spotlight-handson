variable "student_name" {
  type        = string
  description = "Your name — used as part of the bucket name and dataset ID. Use 2-15 lowercase letters, numbers, or hyphens (no spaces). Examples: alex, j-smith, bob99."
  # No default → terraform.tfvars must set this, or apply prompts interactively.
  # The validation block fires before any GCP resource is created (at plan/apply time).

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,13}[a-z0-9]$", var.student_name))
    error_message = "student_name must be 2-15 characters, start and end with a lowercase letter or digit, and contain only lowercase letters, numbers, or hyphens (no spaces or underscores)."
  }
}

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
