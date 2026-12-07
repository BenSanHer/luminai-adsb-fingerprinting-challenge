// ADS-B transmitter identification: lab worksheet for BSc Computer Science students.
// Build from the project root:  typst compile docs/adsb-worksheet.typ
// Restructured successor of adsb-handout.typ (kept unchanged for comparison).

// ---------- Palette ----------
#let teal = rgb("#176663")
#let ink = rgb("#203047")
#let muted = rgb("#5b6b7f")
#let tint-teal = rgb("#e3f2ef")
#let tint-violet = rgb("#eff0fa")
#let tint-amber = rgb("#fbefd9")
#let tint-grey = rgb("#f2f4f8")

// ---------- Page and text ----------
#set document(title: "ADS-B transmitter identification")
#set page(paper: "a4", margin: (x: 20mm, top: 17mm, bottom: 19mm), numbering: "1 / 1")
#set text(size: 10pt, fill: ink, lang: "en")
#set par(leading: 0.6em, spacing: 0.85em, justify: true)
#set list(indent: 0.3em, body-indent: 0.6em, spacing: 0.65em)
#set figure(gap: 0.7em)

// Keep short technical tokens on one line.
#show "ADS-B": box
#show "24-bit": box
#show ref: box
#show raw.where(block: false): box

#set heading(numbering: "1.1")
#show heading: set block(above: 1.35em, below: 0.75em)
#show heading.where(level: 1): set text(size: 15pt, weight: "bold", fill: teal)
#show heading.where(level: 2): set text(size: 12pt, weight: "bold", fill: teal)
#show link: set text(fill: teal)

#show figure.caption: it => block(width: 100%, align(left, text(size: 9pt)[
  *#it.supplement #context it.counter.display(it.numbering).* #it.body
]))

#show raw.where(block: true): it => block(
  width: 100%, fill: tint-grey, inset: 8pt, radius: 4pt, text(size: 8.6pt, it),
)

// Pieces of the diagrams.
#let field(name, len, fill) = block(
  width: 100%, height: 30pt, fill: fill, radius: 3pt, inset: 2pt,
  align(center + horizon)[#text(size: 8.5pt, weight: "bold", name) \ #text(size: 8pt, len)],
)
#let bracket(body) = block(
  width: 100%, stroke: (top: 1pt + teal), inset: (top: 3pt),
  align(center, text(size: 8pt, body)),
)
#let stage(title, detail, tint) = block(
  width: 100%, height: 37pt, radius: 5pt, fill: tint, inset: 3pt,
  align(center + horizon)[#text(size: 9pt, weight: "bold", title) \ #text(size: 8pt, detail)],
)
#let next = align(center + horizon, text(fill: teal, size: 10pt)[→])
#let group-label(body) = block(
  width: 100%, stroke: (bottom: 1pt + teal), inset: (bottom: 3pt),
  align(center, text(size: 8pt, weight: "bold", fill: teal, body)),
)
#let capture(x, w, y, label, fill) = place(dx: x, dy: y, block(
  width: w, height: 13pt, fill: fill, radius: 2pt, inset: (x: 4pt),
  align(left + horizon, text(size: 7.5pt, label)),
))

// =====================================================================
// Title
// =====================================================================
#text(size: 24pt, weight: "bold")[ADS-B transmitter identification]

#block(width: 100%, fill: rgb("#fde8e8"), inset: 8pt, radius: 3pt)[
  #set text(fill: rgb("#991b1b"))
  *Never transmit on 1090~MHz.* Use the SDR for reception only. Connect antennas only to ports marked RX2 and select RX2 for each receiver channel in software.
]

Can you identify an aircraft from a short radio recording? Choose a few aircraft and build a classifier that predicts which one sent each burst. You can use any part of the transmission, from the first pulse to the end of the data block. Test your model on separate captures and see which features it uses to tell the aircraft apart.

You have five two-hour sessions, including Friday’s group presentation. The IQ recordings and the SQLite index of detected bursts are in `iq_recordings/`. You’re welcome to make your own recordings using RX2. If you’d rather stay warm, the supplied recordings are enough for the whole lab. The examples use Python and NumPy. You are welcome to use technical references and AI assistance.

To see which aircraft your antenna is picking up, start reception in the *Receiver* tab of #link("https://github.com/Crayfe/ADS-B_PoC.git")[Crayfe’s ADS-B decoder]. Open the *Map* tab to watch their positions update live.

= ADS-B reports <sec-adsb>

Aircraft periodically broadcast their position, velocity and identity by radio. This is *Automatic Dependent Surveillance–Broadcast (ADS-B)*. The reports are automatic because the pilot does not initiate them. They are dependent because the position comes from the aircraft’s own navigation equipment, usually a satellite navigation receiver.

#grid(
  columns: (0.85fr, 1fr), column-gutter: 6mm, align: horizon,
  [
    #figure(
      image("images/Screenshot From 2026-12-01 20-47-58.png", width: 100%, alt: "Flight tracking map with aircraft icons around Frankfurt am Main."),
      caption: [Traffic near Frankfurt am Main on #link("https://www.flightradar24.com/")[Flightradar24]. Screenshot by the worksheet author.],
    ) <fig-map>
  ],
  [
    Each icon in @fig-map represents an aircraft. A position report helps place it on the map, a velocity report describes its motion, and an identification report can supply its callsign. Flightradar24 combines these updates with other surveillance data.

    The reports in this lab carry a 24-bit aircraft address. Receivers use it to match reports from the same aircraft.
  ],
)

The address tells you which aircraft the transmitter claims to be. ADS-B reports are neither encrypted nor authenticated. The shape of the radio pulses may offer independent clues to the identity of the transmitter.

= DF17 transmissions <sec-signal>
// =====================================================================

The recordings contain *extended squitters* (downlink format 17, or *DF17*). A squitter is a report the aircraft sends without waiting for a request. Each DF17 report occupies 120~µs on the shared 1090~MHz channel (@fig-frame).

#figure(
  kind: image,
  {
    set par(justify: false)
    grid(
      columns: (2fr, 1.5fr, 1.5fr, 2.4fr, 3fr, 1.6fr),
      column-gutter: 3pt, row-gutter: 4pt,
      field([Preamble], [8 µs], tint-amber),
      field([Format (DF)], [5 bits], tint-teal),
      field([Capability], [3 bits], tint-teal),
      field([Aircraft address], [24 bits], tint-teal),
      field([Report content], [56 bits], tint-teal),
      field([Parity], [24 bits], tint-teal),
      bracket[32 IQ samples],
      grid.cell(colspan: 5, bracket[Data block · 112 bits in 112 µs · 448 IQ samples]),
    )
  },
  caption: [Structure of a DF17 burst sampled at 4~MS/s. Field widths are not to scale.],
) <fig-frame>

The first 8~µs form the *preamble*. Four pulses, each 0.5~µs long, start at 0, 1, 3.5 and 4.5~µs. Their spacing helps the receiver find the start of a burst. The preamble has the same pattern for every aircraft. The following 112~µs carry the *data block*, including the aircraft address.

== Pulse-position modulation

The data block carries one bit per microsecond using *pulse-position modulation (PPM)*. A 0.5~µs pulse in the first half of a bit interval represents a 1. A pulse in the second half represents a 0. In @fig-ppm the middle two pulses touch because the 0 ends with a pulse and the 1 begins with one.

#figure(
  image("images/adsb-ppm-waveform.svg", width: 72%, alt: "The bit sequence 1010 produces high intervals from 0 to 0.5, 1.5 to 2.5, and 3.5 to 4 microseconds. The two middle half-microsecond pulses touch."),
  caption: [PPM encoding of `1010`. Solid lines mark bit boundaries and dashed lines mark the middle of each bit.],
) <fig-ppm>

The on/off pattern in @fig-ppm is the *baseband envelope*. During each pulse the transmitter emits a 1090~MHz *carrier* wave.

= IQ recordings <sec-receiver>

The USRP B210 software-defined radio (SDR) recorded 4 million complex samples per second (4~MS/s) around 1090~MHz. At that rate the preamble occupies 32 samples and a complete DF17 burst occupies 480.

Each *IQ sample* is a complex number $x = I + j Q$, where $j$ is the imaginary unit (written `1j` in Python). Its *magnitude*, $abs(x) = sqrt(I^2 + Q^2)$, measures signal strength. Its *phase* is the angle of $x$ in the complex plane. Plotting the magnitude over time makes the pulses visible.

The receiver measures frequency relative to its center frequency. A carrier at 1090~MHz appears at 0~Hz, and one at 1091~MHz appears at +1~MHz. The recording spans offsets from −2 to +2~MHz.

== Decoding a bit

Starting at the beginning of a DF17 burst, skip the 32 preamble samples. At 4~MS/s, each group of four samples after that spans one data bit. Compute the power $I^2 + Q^2$ of each sample and add the powers in each half of the bit. If the first pair has more power, the pulse is in the first half and the bit is 1. If the second pair has more power, the bit is 0.

For example, sample powers of `1, 2, 8, 9` give sums of 3 and 17, so this bit is 0. When the two sums are close, the bit is harder to distinguish.

== Time and frequency plots

An IQ sample has power $P = I^2 + Q^2$ in receiver units. To express that power in *decibels* (dB), divide by a reference power $P_"ref"$ and take $10 log_10(P / P_"ref")$. A level of 0~dB equals the reference power. A level of −20~dB is one hundredth of it.

Each row of the *waterfall* in @fig-iq comes from 32 consecutive IQ samples (8~µs). A Fourier transform separates those samples into frequency bins. For each bin, the squared magnitude of its Fourier coefficient gives its power on a common scale. The color shows that power in decibels, from dark at −42~dB to bright at 0~dB. The window advances by eight samples (2~µs) for the next row.

#figure(
  image("images/adsb-iq-example.svg", width: 95%, alt: "Left: a waterfall of the burst with time running downward. Right: measured IQ magnitude and the ideal four-pulse preamble on a microsecond time axis."),
  caption: [On the left, the bright band near 0~MHz offset shows power concentrated around 1090~MHz during the 120~µs burst. Time increases downward. The right panel shows normalized IQ magnitude on a linear scale. Here the four preamble pulses can be compared with the dashed ideal trace, and data pulses begin at 8~µs.],
) <fig-iq>

// =====================================================================
= RF fingerprinting <sec-fingerprinting>
// =====================================================================

Small differences in transmitter hardware can affect the pulses an aircraft sends. Identifying a transmitter from these differences is called *RF fingerprinting*. You might compare how quickly pulses rise, how their phases change across a burst, or how their power is distributed across frequency. Since every DF17 transmitter sends the same preamble pattern, it provides a convenient point of comparison.

#figure(
  image("images/adsb-preamble-comparison.svg", width: 100%, alt: "Two plots of normalized IQ magnitude over the 8 microsecond preamble, one per aircraft."),
  caption: [Preambles from two aircraft. Each trace is scaled to its own peak magnitude so the pulse shapes are easier to compare.],
) <fig-two>

The traces in @fig-two differ, but the receiver, propagation conditions and noise also affect their shape. A more telling comparison is whether a difference recurs in separate recordings of the same aircraft.

= Classification <sec-classifiers>

A *classifier* learns to predict the aircraft from labeled bursts. Each burst has a *label* (the recorded aircraft address) and a *feature vector* (the numbers you give the model). Those numbers could be the sample magnitudes themselves or measurements such as average pulse height.

#figure(
  kind: image,
  {
    set par(justify: false)
    grid(
      columns: (1fr, 14pt, 1fr, 14pt, 1fr, 14pt, 1fr, 14pt, 1fr),
      row-gutter: 5pt,
      grid.cell(colspan: 3, group-label[Provided with the lab]), [],
      grid.cell(colspan: 5, group-label[Your work]),
      stage([Capture], [Record IQ samples], tint-teal), next,
      stage([Detect], [Locate burst start], tint-teal), next,
      stage([Prepare], [Select samples], tint-violet), next,
      stage([Measure], [Build a feature vector], tint-violet), next,
      stage([Classify], [Predict sender], tint-amber),
    )
    v(3pt)
    block(width: 100%, radius: 5pt, fill: tint-grey, inset: 7pt, align(left, text(size: 9pt)[
      *Training* #h(6pt) features + sender labels from the database → fit the classifier \
      *Prediction* #h(6pt) features of a new burst → fitted classifier → predicted sender
    ]))
  },
  caption: [The receiver has already recorded the signals and located the bursts. The remaining steps show one way to predict the sender.],
) <fig-pipeline>

A *k-nearest neighbors* classifier compares each new burst with the $k$ most similar training examples and takes a vote among their labels. A *support vector machine* (SVM) learns boundaries between classes. One #link("https://www.mdpi.com/2226-4310/11/3/235")[ADS-B study] used the power spectrum as input to an SVM.

Another #link("https://www.mdpi.com/2226-4310/4/4/51")[study] compared carrier phase at the data pulses. Their positions depend on the transmitted bits. The four preamble pulses offer a simpler place to try the same idea because their positions are fixed.

#text(size: 9pt)[
  *Further reading.*
  #link("https://www.faa.gov/air_traffic/technology/equipadsb/capabilities/ins_outs")[FAA overview of ADS-B] #sym.dot.c
  #link("https://studylib.net/doc/28018765/annex-10-volume-iv")[ICAO Annex 10, Volume IV], §§ 3.1.2.2.4–3.1.2.2.5.1.2 and 3.1.2.3.1.2, Figure 3-6 #sym.dot.c
  #link("https://www.mdpi.com/2226-4310/11/3/235")[ADS-B fingerprinting with spectral features and SVM] #sym.dot.c
  #link("https://www.mdpi.com/2226-4310/4/4/51")[ADS-B carrier phase patterns]
]

// =====================================================================
= Dataset <sec-dataset>

Each recording is a stretch of IQ samples saved in one file. Each detection marks a burst in one of those files. Files can overlap in time, so detection counts below are counts of database rows.

== Dataset overview

#table(
  columns: (auto, 1fr), align: left, inset: 4pt, stroke: 0.4pt + muted,
  table.header([*Measure*], [*Value*]),
  [Recordings], [140 files, totaling 124.7~GiB of IQ samples.],
  [Detections], [3,005 across all formats, including 2,265 DF17 messages.],
  [Aircraft addresses], [40 distinct addresses in the DF17 messages. The recording table has 43 distinct address labels across all formats.],
  [Recording duration], [Mean 29.89~s per file, ranging from 0.11 to 115.06~s.],
  [Recording period], [2 November 2026 at 13:42:12 to 3 November 2026 at 10:34:11 UTC, including gaps.],
  [Capture groups], [75 groups after merging overlapping files. Of the 40 DF17 addresses, 18 appear in more than one group.],
)

== Files

The SQLite index (`recordings.sqlite3`) and the raw IQ files belong in `iq_recordings/`. The supplied `dataset.txt` lists all 140 raw filenames.

Each `.c64` filename contains the first detection time in UTC, the aircraft address and the first eight characters of the recording ID. The file containing detection 10 starts ten seconds before its first detection. Use `recordings.start_time` to locate a burst within a file.

The raw files store headerless, little-endian 32-bit floats in I, Q order (NumPy dtype `<c8`). Sample $n$ starts at byte $8 n$. Every recording used a sample rate of 4~MS/s and a center frequency of 1090~MHz.

== Database tables

A row in `recordings` describes one IQ file. Times are Unix timestamps in seconds. The declarations below use the SQLite column names and types.

#table(
  columns: (auto, auto, 1fr), align: left, inset: 4pt, stroke: 0.4pt + muted,
  table.header([*`recordings` column*], [*Declaration*], [*Meaning*]),
  [`id`], [`TEXT PRIMARY KEY`], [Full recording ID.],
  [`icao`, `filename`], [`TEXT NOT NULL`], [Aircraft address label and name of the IQ file.],
  [`first_detection`, `last_detection`], [`REAL NOT NULL`], [Times of the first and last indexed bursts for this recording.],
  [`start_time`], [`REAL NOT NULL`], [Time of the first IQ sample.],
  [`end_time`], [`REAL`], [End of the recording.],
  [`sample_rate`, `center_frequency`], [`REAL NOT NULL`], [Complex samples per second and receiver frequency in hertz.],
  [`sample_format`], [`TEXT NOT NULL`], [Sample encoding, `complex64_le` in these files.],
  [`sample_count`], [`INTEGER NOT NULL`], [Number of complex samples. Defaults to 0.],
  [`pre_roll_truncated`], [`INTEGER NOT NULL`], [Flag for shortened capture before the first detection.],
  [`post_roll_truncated`], [`INTEGER`], [Flag for shortened capture after the last detection.],
  [`status`, `end_reason`], [`TEXT NOT NULL`, `TEXT`], [Recording status and reason the capture ended.],
)

Each row in `detections` refers to one recording through `recording_id`. SQLite indexes this column for lookups.

#table(
  columns: (auto, auto, 1fr), align: left, inset: 4pt, stroke: 0.4pt + muted,
  table.header([*`detections` column*], [*Declaration*], [*Meaning*]),
  [`id`], [`INTEGER PRIMARY KEY`], [Detection ID.],
  [`recording_id`], [`TEXT NOT NULL`], [Foreign key referencing `recordings.id`.],
  [`timestamp`], [`REAL NOT NULL`], [Time of the detected burst.],
  [`sample_offset`], [`INTEGER NOT NULL`], [Sample index in the receiver stream.],
  [`message`], [`TEXT NOT NULL`], [Decoded Mode S message in hexadecimal.],
  [`aircraft_state`], [`TEXT NOT NULL`], [JSON snapshot of aircraft information at detection time.],
)

= Suggested approach <sec-tasks>

You’re free to choose your own strategy. If you’re looking for a place to start, here’s how to read a burst and a few ideas for working with the recordings.

== Reading a burst

Run from the project directory, this example reads the preamble of detection 10. Subtracting the file’s start time from the detection timestamp gives the time in seconds from the start of the file. The database field `sample_offset` counts from the start of the receiver stream.

```python
from pathlib import Path
import sqlite3
import numpy as np

root = Path("iq_recordings")
with sqlite3.connect(root / "recordings.sqlite3") as db:
    name, t, start, rate = db.execute("""
        SELECT r.filename, d.timestamp, r.start_time, r.sample_rate
        FROM detections AS d JOIN recordings AS r ON d.recording_id = r.id
        WHERE d.id = 10
    """).fetchone()

index = round((t - start) * rate)
iq = np.fromfile(root / name, dtype="<c8", count=32, offset=8 * index)
```

For detection 10, the expected file index is 51,604,714. A plot of `np.abs(iq)` should show the four pulses in @fig-iq. To read a whole DF17 burst at 4~MS/s, use `count=480`.

== Choosing training and test captures

One indexed detection can serve as one labeled example. A DF17 message has 28 hex digits and its first five bits encode 17. The six hex digits after the first byte are the aircraft address. In all 2,265 indexed DF17 messages, this address matches the linked `recordings.icao`. Other bursts visible in the same file may come from different aircraft.

Choose aircraft that appear in more than one capture group so you can test each on a separate recording. Overlapping files can contain the very same burst. You can use `start_time` and `end_time` to group files that overlap, even through a chain of recordings (@fig-groups). Keep each group together when splitting the data.

#figure(
  kind: image,
  block(width: 100%, height: 84pt, {
    capture(0%, 30%, 0pt, [File 1 · aircraft A], tint-teal)
    capture(22%, 28%, 16pt, [File 2 · aircraft B], tint-violet)
    capture(44%, 18%, 32pt, [File 3 · aircraft A], tint-teal)
    capture(72%, 22%, 48pt, [File 4 · aircraft B], tint-violet)
    place(dx: 0%, dy: 68pt, block(width: 62%, bracket[*Group 1*]))
    place(dx: 72%, dy: 68pt, block(width: 22%, bracket[*Group 2*]))
    place(right + top, dy: 71pt, text(size: 8pt, fill: muted)[time →])
  }),
  caption: [Files 1 and 3 both overlap file 2, so the first three files belong in one group. File 4 can be assigned separately.],
) <fig-groups>

== Testing a classifier

One simple classifier divides each burst’s magnitude trace by its peak (if nonzero) and predicts the label of the nearest training trace. You can use other features, another part of the transmission or a different model. Use the training groups to make those choices and save the test groups for the final comparison.

Inspect which features your classifier actually uses. For example, shuffle one feature across bursts set aside within the training data and see which predictions change. If shuffling the samples that carry the address changes many predictions, the model may be reading the address from the pulse pattern.

= Friday presentation

Show one prediction on a held-out recording, live or on video. Show the part of the burst you used, then reveal the recorded address. Explain what you learned about the features your model relied on.

Give the number of bursts and capture groups per aircraft on each side of the split. Compare your test accuracy with always predicting the most frequent training aircraft. A confusion matrix with aircraft labels shows which aircraft the model mixed up. Discuss one error or limitation and what you would try next.

#heading(numbering: none)[Glossary]
// =====================================================================

#{
  set text(size: 9pt)
  set par(justify: false, leading: 0.55em, spacing: 0.6em)
  set terms(hanging-indent: 0.9em, spacing: 0.6em)
  grid(
    columns: (1fr, 1fr), column-gutter: 8mm,
    [
      / ADS-B: Automatic Dependent Surveillance–Broadcast. Aircraft broadcast reports about themselves by radio.
      / Burst: One short radio transmission. A DF17 burst lasts 120~µs.
      / Preamble: The fixed first 8~µs of a DF17 burst, made of four 0.5~µs pulses.
      / DF17, extended squitter: The unsolicited 112-bit report type used in this lab.
      / Aircraft address: 24-bit number carried in each report. The lab uses this address as the label.
      / PPM: Pulse-position modulation. The position of a pulse within its bit interval encodes the bit.
      / Carrier: The 1090~MHz wave that the transmitter emits during each pulse.
      / Baseband envelope: The on/off pattern of the pulses, without the carrier.
      / SDR: Software-defined radio. Hardware digitizes a frequency band, software does the rest.
    ],
    [
      / IQ sample: One complex number $I + j Q$ recorded by the receiver.
      / MS/s: Million samples per second.
      / Spectrum: Distribution of signal power across frequency.
      / Waterfall: Spectra of consecutive short time windows, shown as rows.
      / Feature: One numerical input to a classifier. Several features form a feature vector.
      / Label: The class assigned to a training or test example, such as an aircraft address.
      / Held-out data: Examples kept apart from training and from all design choices, used for the final test.
      / Baseline: A simple prediction rule for comparison, such as always choosing the most frequent training aircraft.
      / Confusion matrix: Table of counts with recorded classes as rows and predicted classes as columns.
    ],
  )
}
