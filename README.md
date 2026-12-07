# LUMINAi Challenge: ADS-B transmitter identification

Can you tell which aircraft sent a recorded ADS-B burst? Choose your own features and model. You can use any part of the transmission, including the whole burst. Test on separate captures and explain which features your classifier relied on.

The worksheet describes the dataset in §6, suggests an approach in §7, and outlines the Friday presentation in §8. [Read the worksheet](docs/adsb-worksheet.pdf).

**Never transmit on 1090 MHz.** If you make your own recordings, connect antennas only to ports marked RX2 and select RX2 for each receiver channel in software.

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
   source .venv/bin/activate        # PowerShell: .\.venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```

3. Your instructor supplies the raw `.c64` recordings, `recordings.sqlite3`, and the file list `dataset.txt`. Place them together in `iq_recordings/` and keep the original filenames. The IQ files total about 125 GiB.

   The IQ files are far too large for git. `.gitignore` keeps everything in this folder out of git except the placeholder `.gitkeep`, so never force-add the recordings.

4. To check your setup, run the example in §7.1, “Reading a burst,” from the repository root. For detection 10 the expected file-relative index is 51,604,714.

## Libraries

`requirements.txt` lists NumPy, SciPy, matplotlib and scikit-learn. Use these. Ask your instructor before you add another library. You may use AI assistance.

## Repository layout

| Path | Content | In git |
|---|---|---|
| `docs/adsb-worksheet.pdf` | Student worksheet and Friday presentation brief | yes |
| `docs/adsb-worksheet.typ` | Typst source for the worksheet | yes |
| `docs/images/` | Four figures used by the worksheet | yes |
| `iq_recordings/` | IQ files, SQLite index, and file list from your instructor | folder yes, contents **no** |
| `requirements.txt` | Python libraries | yes |

To rebuild the worksheet, run `typst compile docs/adsb-worksheet.typ` from the repository root.

Suggested folders for your own work

| Path | Content |
|---|---|
| `src/` | Shared Python code for loading data, splitting captures, extracting features, and evaluating models |
| `notebooks/` | Exploration and plots |
| `results/` | Figures and tables for Friday's presentation |

## Working as a team

- **Plan.** Agree on Monday who works on what. Section 7 suggests one way to get started.
- **Generated data stays local.** `.gitignore` excludes `*.npy` and `*.npz`. Commit the code that writes your dataset file instead, so that everyone can create the file on their own machine.
- **Small steps.** Pull before you start, commit small working steps and push often. If two people change the same file, work on a branch and merge it once your code runs.

## License

The project uses the [MIT License](LICENSE), with an exception for the worksheet PDF. Figure 1 is the worksheet author’s screenshot of traffic near Frankfurt am Main on [Flightradar24](https://www.flightradar24.com/).

This repository is public. Keep passwords, tokens and personal data out of commits.
