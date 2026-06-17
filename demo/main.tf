# Terraform Tech Spotlight — Demo Config
# Provisions a GCS bucket + CSV object + BigQuery dataset + external table.
# Runs in Google Cloud Shell (Terraform pre-installed, ADC automatic).
# Source: hashicorp/google v7.36.0 (verified 2026-06-16)

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

provider "google" {
  project = var.project != "" ? var.project : null # null → provider reads GOOGLE_CLOUD_PROJECT
  region  = var.location
  # No credentials block — Cloud Shell supplies Application Default Credentials automatically.
}

# Resolves the active project for use in outputs (console URLs, punchline query).
data "google_client_config" "current" {}

locals {
  project_id  = var.project != "" ? var.project : data.google_client_config.current.project
  bucket_name = "tf-spotlight-hot-sauces" # stable, readable; Phase 2 adds a unique suffix here
  dataset_id  = "hot_sauces"              # underscores only (BigQuery rule)
  table_id    = "sauces"
  csv_object  = "hot_sauces.csv"
}

# ---------------------------------------------------------------------------
# GCS bucket — holds the hot-sauces CSV
# ---------------------------------------------------------------------------
resource "google_storage_bucket" "demo" {
  name                        = local.bucket_name
  location                    = var.location # single-variable colocation (D-11)
  force_destroy               = true         # DEMO-01 / D-12: clean destroy of non-empty bucket
  uniform_bucket_level_access = true         # recommended; top-level boolean
  storage_class               = "STANDARD"   # free-tier eligible in us-central1
}

# ---------------------------------------------------------------------------
# GCS object — uploads the vendored CSV
# ---------------------------------------------------------------------------
resource "google_storage_bucket_object" "csv" {
  name   = local.csv_object
  bucket = google_storage_bucket.demo.name
  source = "${path.module}/data/hot_sauces.csv" # static source → idempotent (D-09)
}

# ---------------------------------------------------------------------------
# BigQuery dataset
# ---------------------------------------------------------------------------
resource "google_bigquery_dataset" "demo" {
  dataset_id                 = local.dataset_id
  location                   = var.location # same variable as bucket → colocation (D-11)
  delete_contents_on_destroy = true         # DEMO-04 / D-12: drop tables on destroy
}

# ---------------------------------------------------------------------------
# BigQuery external table — reads CSV in place from GCS (Pattern A, D-05)
# ---------------------------------------------------------------------------
resource "google_bigquery_table" "sauces" {
  dataset_id          = google_bigquery_dataset.demo.dataset_id
  table_id            = local.table_id
  deletion_protection = false # DEMO-04 / D-12: REQUIRED explicit in provider 7.x

  external_data_configuration {
    autodetect    = true # D-05: infer schema from CSV header
    source_format = "CSV"
    source_uris   = ["gs://${google_storage_bucket.demo.name}/${google_storage_bucket_object.csv.name}"]

    csv_options {
      quote             = "\"" # REQUIRED inside csv_options (provider 7.x; omitting → validate error)
      skip_leading_rows = 1    # skip the header row
    }
  }
}
