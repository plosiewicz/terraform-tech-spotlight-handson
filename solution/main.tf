# Terraform Tech Spotlight — Hands-On SOLUTION (rescue copy). All blanks are pre-filled.
# If you ran terraform apply in starter/, run: cd ../starter && terraform destroy  # before applying here.
# Provisions a GCS bucket + CSV object + BigQuery dataset + external table.
# Runs in Google Cloud Shell (Terraform pre-installed, ADC automatic).
# Source: hashicorp/google v7.36.0, hashicorp/random v3.9.0 (verified 2026-06-16)

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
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
  project_id = var.project != "" ? var.project : data.google_client_config.current.project

  # GCS: hyphens OK; underscores avoided for DNS compatibility (per RESEARCH Pattern 1)
  # Format: hs-<student_name>-<8-char hex suffix>
  # Maximum length: 3 + 15 + 1 + 8 = 27 chars — well within the 63-char GCS limit.
  bucket_name = "hs-${var.student_name}-${random_id.suffix.hex}"

  # BigQuery: hyphens NOT allowed; replace() converts hyphens to underscores (Pitfall 2)
  # Example: "alex-smith" → "alex_smith_sauces"
  dataset_id = "${replace(var.student_name, "-", "_")}_sauces"

  table_id   = "sauces"
  csv_object = "hot_sauces.csv"
}

# ---------------------------------------------------------------------------
# Random suffix — collision-proof bucket naming
# ---------------------------------------------------------------------------
# Generates an 8-char hex suffix (byte_length=4 → 4 bytes → 8 hex chars).
# No keepers: stable across re-applies in the same working directory.
# 2^32 combinations; at 20 students collision probability is ~0.000002%.
resource "random_id" "suffix" {
  byte_length = 4 # → 8-char hex string, e.g. "a1b2c3d4"
  # No keepers: generated once at first apply, stable for destroy in the same directory.
}

# ---------------------------------------------------------------------------
# GCS bucket — holds the hot-sauces CSV
# ---------------------------------------------------------------------------
resource "google_storage_bucket" "demo" {
  name                        = local.bucket_name
  location                    = var.location # single-variable colocation
  force_destroy               = true         # clean destroy of non-empty bucket (Pitfall 8)
  uniform_bucket_level_access = true         # recommended; top-level boolean
  storage_class               = "STANDARD"   # free-tier eligible in us-central1
}

# ---------------------------------------------------------------------------
# GCS object — uploads the vendored CSV
# ---------------------------------------------------------------------------
resource "google_storage_bucket_object" "csv" {
  name   = local.csv_object
  bucket = google_storage_bucket.demo.name
  source = "${path.module}/data/hot_sauces.csv" # vendored CSV in this directory
}

# ---------------------------------------------------------------------------
# BigQuery dataset
# ---------------------------------------------------------------------------
resource "google_bigquery_dataset" "demo" {
  dataset_id                 = local.dataset_id
  location                   = var.location # same variable as bucket → colocation
  delete_contents_on_destroy = true         # drop tables on destroy (Pitfall 8)
}

# ---------------------------------------------------------------------------
# BigQuery external table — reads CSV in place from GCS (Pattern A)
# ---------------------------------------------------------------------------
resource "google_bigquery_table" "sauces" {
  dataset_id          = google_bigquery_dataset.demo.dataset_id
  table_id            = local.table_id
  deletion_protection = false # REQUIRED explicit in provider 7.x (Pitfall 7); without this, destroy fails

  external_data_configuration {
    autodetect    = true # infer schema from CSV header
    source_format = "CSV"
    source_uris   = ["gs://${google_storage_bucket.demo.name}/${google_storage_bucket_object.csv.name}"]

    csv_options {
      quote             = "\"" # REQUIRED inside csv_options (provider 7.x; omitting → validate error)
      skip_leading_rows = 1    # skip the header row
    }
  }
}
