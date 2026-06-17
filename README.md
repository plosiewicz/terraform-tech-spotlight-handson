# Terraform Hands-On: Build Your Own Cloud Dataset

In about 15 minutes you will use **Terraform** to create real Google Cloud
infrastructure *from code* — a storage bucket, a CSV file, and a queryable
BigQuery table — then run a SQL query to find the world's hottest hot sauce.

You will edit **one line**, run **three commands**, and watch your own resources
appear in the Google Cloud console.

> **New to this?** Each step below has a **▶ Do this** (the commands) and a
> **💡 The point** (why the step exists / what it's teaching). If you only read
> the ▶ parts you'll finish the lab; read the 💡 parts to understand it.

---

## What you're building

```
            terraform apply
                  │
   ┌──────────────┼─────────────────┐
   ▼              ▼                  ▼
 GCS bucket   hot_sauces.csv    BigQuery dataset + table
 (storage)    (uploaded into    (a SQL "view" that reads
              the bucket)        the CSV in place)
```

Four resources, created in the right order automatically:
1. a **GCS bucket** (cloud file storage),
2. the **hot_sauces.csv** uploaded into it,
3. a **BigQuery dataset** (a container for tables), and
4. a **BigQuery external table** that lets you run SQL against the CSV.

💡 **The point:** this is *infrastructure as code*. Instead of clicking through
the cloud console, you declare what you want in `.tf` files. The same code
produces the same infrastructure every time, for anyone — reviewable, versioned,
reproducible.

---

## Before you start

You need a **billing-enabled Google Cloud project** and **Google Cloud Shell**.
There is nothing to install — Cloud Shell runs in your browser with Terraform and
`gcloud` pre-installed and pre-authenticated.

➡️ **Complete [`SETUP.md`](SETUP.md) before class** (about 5 minutes). It walks you
through pointing Cloud Shell at your project and enabling two APIs.

---

## Repo layout

| Folder | What it is |
|--------|------------|
| `starter/` | **You work here.** One value to fill in, then apply. |
| `solution/` | Rescue copy with the name pre-filled — use it if you get stuck. |
| `demo/` | The version your facilitator demos (hardcoded names). Reference only. |

---

## Step 1 — Get the code

**▶ Do this** (in Cloud Shell):
```bash
git clone https://github.com/plosiewicz/terraform-tech-spotlight-handson.git
cd terraform-tech-spotlight-handson/starter
```

💡 **The point:** everything you need is in `starter/`. The Terraform files
(`main.tf`, `variables.tf`, `outputs.tf`) and the CSV are already here — you don't
write Terraform from scratch, you run and read it.

---

## Step 2 — The one edit

**▶ Do this:** open `terraform.tfvars` (click the pencil/editor icon in Cloud Shell,
or `nano terraform.tfvars`) and change:
```hcl
student_name = "todo"
```
to your name:
```hcl
student_name = "alex"
```
**Name rules:** 2–15 characters, lowercase letters / numbers / hyphens only, no
spaces or underscores. Examples: `alex`, `j-smith`, `bob99`.

💡 **The point:** this single variable is your only input, and it personalizes the
names of everything you create. It matters because **GCS bucket names are globally
unique across all of Google Cloud** — if everyone used the same name, only the first
person to apply would succeed. Your config combines your name with a random suffix
(`hs-alex-a1b2c3d4`) so 20 people can run this at the same time without colliding.
That "generate uniqueness instead of hardcoding it" trick is a real production
pattern.

---

## Step 3 — The three commands

**▶ Do this:**
```bash
terraform init     # 1. download the Google + random providers
terraform plan     # 2. preview what will be created — changes NOTHING yet
terraform apply    # 3. create it for real (type "yes" when prompted)
```

💡 **The point of each command:**
- **`init`** downloads the *providers* — the plugins that teach Terraform how to
  talk to Google Cloud's APIs. Run once per project.
- **`plan`** is a dry run. It shows you exactly what Terraform *would* do and makes
  no changes. Reading the plan before applying is the habit that makes
  infrastructure-as-code safe — you never apply blind.
- **`apply`** actually makes the API calls. It takes ~30 seconds. Try running it a
  second time: it will say **"No changes"** — Terraform is *idempotent*, it
  converges to your declared state instead of blindly repeating work.

---

## Step 4 — The reveal

After `apply` finishes, Terraform prints your **outputs**:
- **`bucket_console_url`** — open it to see your GCS bucket and the CSV inside.
- **`bigquery_console_url`** — open it to see your BigQuery dataset.
- **`run_this_query`** — paste this SQL into the BigQuery query editor and run it to
  find the hottest sauce. 🌶️

**▶ Raise your hand when your outputs appear — that's the finish line.**

💡 **The point:** notice you just queried a CSV that's sitting in *storage* (GCS)
using a *query engine* (BigQuery) — **without ever copying the data**. That's what
the "external table" in `main.tf` does: it's a thin pointer at the file in the
bucket. The data lives in **one** place; BigQuery just gives you a SQL front door to
it. Storage layer + query layer, wired together by Terraform — that's the
data-architecture idea behind the whole lab.

---

## Step 5 — Why your bucket name is unique

Look at `main.tf`: the bucket name is `hs-${var.student_name}-${random_id.suffix.hex}`.
The `random_id` resource generates an 8-character hex suffix once, on your first
apply, and keeps it stable afterward.

💡 **The point:** even two students named "alex" get completely different bucket
names (`hs-alex-a1b2c3d4` vs `hs-alex-9f8e7d6c`). This is how real teams avoid
global-name collisions without hand-assigning unique IDs.

---

## Step 6 — Stuck?

If your `starter/` config won't apply and you want a working version immediately:
```bash
cd ../solution
terraform init
terraform apply     # student_name is pre-filled as "solution"
```

💡 **The point:** `solution/` is structurally identical to `starter/` with the name
already filled in — a safety net so nobody is stranded. (If you already applied in
`starter/`, run `terraform destroy` there first so you don't leave two sets of
resources running.)

---

## Step 7 — Clean up

**▶ Do this when you're done:**
```bash
terraform destroy   # type "yes" — removes everything you created
```

💡 **The point:** `destroy` tears down exactly what you built — the bucket, the CSV,
the dataset, and the table — in one command. It knows what to delete because
Terraform tracks your resources in a local **state file** (`terraform.tfstate`).
**Destroy before you close Cloud Shell.** If you lose the state file, Terraform can
no longer track those resources and you'd have to delete them by hand in the console.

---

## Does this cost anything?

Effectively **$0**. The CSV is a few kilobytes (well inside Cloud Storage's Always
Free tier) and the query scans a tiny amount of data (far under BigQuery's free
monthly allowance). A billing account must be *attached* to your project — but
attached is not the same as charged. It's a gate, not a bill.

---

## How `starter/` and `demo/` differ

Same four resources, same architecture. The difference: `demo/` hardcodes its names
(`tf-spotlight-hot-sauces`) because one presenter runs it; `starter/` parameterizes
the names with your `student_name` + a random suffix so a whole class can run it at
once. Compare the two `main.tf` files — that's the only meaningful change.
