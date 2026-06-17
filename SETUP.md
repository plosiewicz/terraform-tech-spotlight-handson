# Pre-Class Setup: Getting Ready for the Terraform Demo

**Complete before class — takes about 5 minutes**

## Assumptions

This checklist assumes:

- **You already have a Google Cloud project with a billing account attached.** You will not
  create a project or set up billing — you will just point Cloud Shell at the project you
  already have.
- **You will use Google Cloud Shell** (browser-based) for the exercise — no local installs,
  no credentials to configure.
- The demo costs effectively **~$0** (a few kilobytes of data, well inside the Always Free
  tier).

If you do **not** have a billing-enabled project, contact the facilitator before class — see
Troubleshooting at the bottom.

---

This is the only setup required before our session. The actual Terraform work happens live
during class. Because we use Google Cloud Shell, there is nothing to install on your own
machine — your browser is the only tool you need.

All you need to do is point Cloud Shell at your project, turn on two services, and run two
checks to confirm you are ready. Do this **the day before class** if you can, so any surprise
has time to sort itself out.

---

## Step 1: Identify Your Project

**What you are doing:** Confirming which Google Cloud project you will use and finding its
**project ID** — the value you will paste into the commands below.

1. Go to [console.cloud.google.com](https://console.cloud.google.com)
2. Click the **project selector** at the top of the page
3. Pick the project you want to use for this exercise (any project with a billing account
   attached works — the demo costs ~$0, well inside the Always Free tier)
4. Note the **project ID** shown next to the project name

> Use the **project ID**, not the project display name or the numeric Project Number.
> A project ID looks like `myname-terraform-2026` or `myname-terraform-2026-abc123`.
> Wherever you see `YOUR_PROJECT_ID` below, substitute this value.

If you are unsure whether billing is attached, you can confirm in the Console under
**Billing** (the project should show a linked billing account). You do not need to change
anything — just confirm it is there.

---

## Step 2: Set Your Project in Cloud Shell

**What you are doing:** Pointing Google Cloud Shell at your project so every command you run
targets the right workspace.

1. Open [shell.cloud.google.com](https://shell.cloud.google.com) in your browser
2. Sign in with **the same Google account** that owns the project from Step 1
3. Run this command (replace `YOUR_PROJECT_ID` with your actual project ID):

```bash
gcloud config set project YOUR_PROJECT_ID
```

**Expected result:** No error output; the shell prompt returns immediately. You should see
something like `Updated property [core/project].`

> Cloud Shell automatically authenticates you as your logged-in Google account. You do NOT
> need to run `gcloud auth login` or set up any credentials — this is one of the main
> reasons we use Cloud Shell for this exercise.

---

## Step 3: Enable the Two Required APIs

**What you are doing:** GCP has hundreds of services; each must be explicitly turned on for
your project. Think of it as "installing" Cloud Storage and BigQuery for your project.
Terraform needs both APIs active before it can create resources. (Even if your project is
not brand new, these two may not be enabled yet — this step is quick and safe to run.)

Run this command in Cloud Shell:

```bash
gcloud services enable storage.googleapis.com bigquery.googleapis.com
```

**Expected output:** After 30-60 seconds you will see:

```
Operation "operations/..." finished successfully.
```

**Notes:**
- This command is **idempotent** — safe to run multiple times. If the two APIs are already
  on, it returns instantly with success.
- If the command times out (rare), simply re-run it — the operation continues in the
  background and re-running will report success.

---

## Step 4: Verify You Are Ready

**What you are doing:** Running two lightweight checks that create nothing and cost nothing,
to confirm both APIs are enabled and Cloud Storage is responding. These are your "all clear"
signal.

### Check 1 — Confirm both APIs are enabled

```bash
gcloud services list --enabled --filter="name:(storage.googleapis.com OR bigquery.googleapis.com)"
```

**Expected output (two rows):**

```
NAME                         TITLE
bigquery.googleapis.com      BigQuery API
storage.googleapis.com       Cloud Storage API
```

If either row is missing, re-run Step 3 and wait 60 seconds before checking again.

### Check 2 — Confirm Cloud Storage is responding

```bash
gcloud storage buckets list --project=YOUR_PROJECT_ID
```

**Expected result:** Empty output (`Listed 0 items.`) or a list of any existing buckets in
your project. A clean exit with **no permission error** confirms that both billing and the
Storage API are working.

If this command returns cleanly, you are ready for class.

---

## Troubleshooting

### "Error 403: The billing account for the owning project is disabled"

The project you selected does not have an active billing account, or you picked the wrong
project.

1. In the GCP Console → **Billing**, confirm a billing account is linked to this specific
   project.
2. If it is not, switch to a different project of yours that does have billing (Step 1), or
   link a billing account to this one.
3. If you cannot resolve it before class, contact the facilitator — we can pair you with a
   neighbor or provide a pre-provisioned project.

### "Permission denied" or "Error 403: The caller does not have permission"

This usually means you are not in Cloud Shell, or Cloud Shell is logged in to a different
Google account than the one that owns the project.

1. Confirm you are in Cloud Shell: the URL should be `shell.cloud.google.com` and the
   terminal header should show your Google account email.
2. Confirm you are using the **same Google account** that owns the project in Step 1.
3. Re-run: `gcloud config set project YOUR_PROJECT_ID`

---

If all four steps complete without errors, you are ready for class. See you there.
