# Syros EV digital twin — Codespaces runbook

This repo has a deliberately minimal GitHub Codespaces configuration for the **Kia Syros EV digital twin**. The page in `docs/` is static GitHub Pages. A real Simulink run needs licensed MATLAB, Simulink and Simscape; Codespaces supplies the Linux machine, not the MathWorks licence.

## Free-tier guardrails

Use the setup below and keep a payment method off the GitHub account.

| Item | Setting |
|---|---|
| Machine | **2-core**, 8 GB |
| Included compute | **120 core-hours/month** → 60 active hours at 2 cores |
| Included storage | **15 GB-month/month** |
| Idle timeout | **30 minutes** |
| Default retention | **0–30 days** (GitHub cap) |
| Prebuilds | **Off** |
| MATLAB | Not bundled; licensed installation required |
| Payment method | **Do not add one**; quota exhaustion blocks use instead of billing |

Official limits, retrieved for this implementation:

- [Codespaces billing and included quotas](https://docs.github.com/en/billing/concepts/product-billing/github-codespaces)
- [Automatic deletion of codespaces — 0–30 days](https://docs.github.com/en/codespaces/setting-your-user-preferences/configuring-automatic-deletion-of-your-codespaces)

## 45-day request: platform limit

A **45-day automatic expiry cannot be set**. GitHub's hard maximum retention is **30 days**, and the UI/CLI/API accept only 0–30 days. There is no repository-level setting that raises it. The implementation therefore uses the documented maximum only when needed and recommends the free-tier-safe setting:

- **For strict free-tier storage:** set retention to **0 days** (delete when stopped) or **1 day**.
- **For a longer review window:** set **30 days**; this is the maximum GitHub allows.
- **Never use “Keep codespace”** for a long-lived demo; it defeats automatic deletion and continues consuming the 15 GB-month storage allowance.

If a 45-day review window is non-negotiable, use a calendar reminder/export the run artifacts and manually recreate a Codespace later. There is no honest way to make GitHub auto-delete a Codespace at day 45.

## Create a Codespace

### Browser

1. Open the launch URL:
   <https://codespaces.new/Anmol-G-K/Systems-Engineering-for-Electric-Vehicles?quickstart=1>
2. Choose **2-core**.
3. Do **not** add a payment method, prebuild, or larger machine.
4. Let the devcontainer run `scripts/codespaces_bootstrap.sh`.

### GitHub CLI

```bash
gh codespace create \
  --repo Anmol-G-K/Systems-Engineering-for-Electric-Vehicles \
  --branch main \
  --machine basicLinux32gb \
  --retention-period 30
```

Set the account-level retention to 0–1 day if storage strictness matters more than the review window:

<https://github.com/settings/codespaces>

## Live Simulink test

The container intentionally does **not** download MATLAB during setup.

```bash
bash scripts/check_live_matlab.sh
```

If MATLAB is missing:

```bash
bash scripts/install_matlab.sh
```

That script explains the licensed installation options and exits. It does not bypass licensing, and it does not download a multi-GB product into the free storage quota.

After MATLAB/Simulink/Simscape is available on PATH:

```bash
bash scripts/run_live_test.sh
```

Equivalent direct call:

```bash
matlab -batch "run('scripts/live_simulink_test.m')"
```

The test:

- initialises from `twin/high_fidelity_init.m`;
- opens the saved `twin/SyrosEV_HighFidelity.slx`;
- runs a **15 s** reduced segment at **1 kHz / 100 µs**, not the full 1,180 s cycle;
- leaves the saved model unmodified;
- writes `live-results/live_test_*.mat`, a summary CSV and white-background figures.

`live-results/` is generated data and is ignored by Git.

## After the test

1. Stop the Codespace.
2. Delete it immediately if you do not need it:
   ```bash
   gh codespace delete --codespace "$CODESPACE_NAME"
   ```
3. Do not push generated `.mat` files or `live-results/`.
4. Do not add a payment method to cover overage.

## If MATLAB is not available

Use [MATLAB Online](https://matlab.mathworks.com/) with your institution's entitlement. Open `twin/SyrosEV_HighFidelity.slx` and run `scripts/live_simulink_test.m`.

The GitHub Pages site is the evidence layer: it shows the recorded run, but it cannot execute Simulink.
