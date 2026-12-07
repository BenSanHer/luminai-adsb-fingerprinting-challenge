# LUMINAi Challenge: ADS-B transmitter identification

Can the first 8 µs of an ADS-B radio burst tell you which aircraft sent it? Your team builds a classifier that sees only the preamble of a burst and predicts the sender.

The assignment, the background and the week plan are in the worksheet: [docs/adsb-worksheet.pdf](docs/adsb-worksheet.pdf).

## Setup

You need git and Python 3.10 or newer.

1. Clone the repository and change into it.

   ```bash
   git clone https://github.com/securityinmobility/LUMINAi-Challenge.git
   cd LUMINAi-Challenge
   ```

2. Create a virtual environment and install the libraries.

   ```bash
   python -m venv .venv
   source .venv/bin/activate        # Windows: .venv\Scripts\activate
   pip install -r requirements.txt
   ```

3. Copy the recordings. Your instructor hands out the IQ files and the database. Copy them into the folder `iq_recordings/` so that this file exists:

   ```text
   iq_recordings/recordings.sqlite3
   ```

   The IQ files are far too large for git. `.gitignore` keeps everything in this folder out of git except the placeholder `.gitkeep`, so never force-add the recordings.

4. Check your setup with Task 1 of the worksheet. Run its code from the root of the repository. The computed index must be 51,604,714.

## Libraries

`requirements.txt` lists NumPy, SciPy, matplotlib and scikit-learn. Use these. Ask your instructor before you add another library. You may use AI assistance.

## Repository layout

| Path | Content | In git |
|---|---|---|
| `docs/adsb-worksheet.pdf` | Assignment, background, week plan | yes |
| `iq_recordings/` | IQ files and `recordings.sqlite3` from your instructor | folder yes, contents **no** |
| `requirements.txt` | Python libraries | yes |

Suggested folders for your own work. Create them when you need them:

| Path | Content |
|---|---|
| `src/` | Shared Python code: dataset, split, features, evaluation |
| `notebooks/` | Exploration and plots |
| `results/` | Figures and tables for Friday's presentation |

## Working as a team

- **Plan.** Agree on Monday who works on what. Section 6 of the worksheet has a suggested plan.
- **Generated data stays local.** `.gitignore` excludes `*.npy` and `*.npz`. Commit the code that writes your dataset file instead, so that everyone can create the file on their own machine.
- **Small steps.** Pull before you start, commit small working steps and push often. If two people change the same file, work on a branch and merge it once your code runs.

## The one rule

Predict from the preamble only: the 32 complex samples at the start of each burst. Message contents, addresses, filenames and timestamps may be used to select, locate, label and group examples, but never as features.

## License

This repository is public. Everything you push is visible to everyone and is published under the [MIT License](LICENSE), so never commit passwords, tokens or personal data.

The worksheet `docs/adsb-worksheet.pdf` is not covered by the MIT License. It contains third-party material: Figure 1 is © Flightradar24 AB.
