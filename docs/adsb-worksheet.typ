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
#let rule-grey = rgb("#c3ccd6")

// ---------- Page and text ----------
#set document(title: "ADS-B transmitter identification: lab worksheet")
#set page(paper: "a4", margin: (x: 20mm, top: 17mm, bottom: 19mm), numbering: "1 / 1")
#set text(size: 10pt, fill: ink, lang: "en")
#set par(leading: 0.6em, spacing: 0.85em, justify: true)
#set list(indent: 0.3em, body-indent: 0.6em, spacing: 0.65em)
#set enum(indent: 0.3em, body-indent: 0.6em, spacing: 0.65em)
#set table(stroke: 0.5pt + rule-grey, inset: 4.5pt)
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

// ---------- Building blocks ----------
// Tinted box with a bold lead-in.
#let callout(title, body, fill: tint-teal) = block(
  width: 100%, fill: fill, inset: 9pt, radius: 4pt, above: 1.1em, below: 1.1em,
)[#text(weight: "bold", fill: teal, title) #h(0.2em) #body]

// One numbered task. `tag` is an optional badge on the right.
#let task(n, title, tag: none, body) = block(
  width: 100%, breakable: false,
  stroke: (left: 2.5pt + teal),
  inset: (left: 11pt, top: 3pt, bottom: 3pt),
  above: 1.15em, below: 1.15em,
)[
  #block(below: 0.75em, sticky: true)[
    #text(size: 11.5pt, weight: "bold", fill: teal)[Task #n · #title]
    #if tag != none {
      h(1fr)
      box(fill: tint-amber, inset: (x: 5pt, y: 2.5pt), radius: 3pt, text(size: 8.5pt, weight: "bold", tag))
    }
  ]
  #body
]

// Self-check line that closes a task.
#let done(body) = block(
  width: 100%, fill: tint-teal, inset: (x: 7pt, y: 5pt), radius: 3pt, above: 0.9em,
)[#text(weight: "bold", fill: teal)[Done when] #body]

// Unnumbered sub-heading that groups tasks.
#let part(title) = heading(level: 2, numbering: none, title)

// Empty tick box and a checklist built from it.
#let tick = box(width: 7.5pt, height: 7.5pt, stroke: 0.7pt + ink, radius: 1.5pt, baseline: 0.5pt)
#let checklist(..items) = grid(
  columns: (15pt, 1fr), row-gutter: 0.7em,
  ..items.pos().map(it => (tick, it)).flatten(),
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
#text(size: 9pt, weight: "bold", fill: teal, tracking: 0.8pt)[LAB WORKSHEET]
#v(-5pt)
#text(size: 24pt, weight: "bold")[ADS-B transmitter identification]
#v(-3pt)
#text(size: 12pt, fill: muted)[Can the first 8~µs of a radio burst tell you which aircraft sent it?]

#callout[Your task.][
  Every ADS-B transmission begins with the same 8~µs preamble. Build a classifier that sees only this preamble, 32 complex samples, and predicts which of several known aircraft sent the burst. Train it on recorded IQ samples, test it on separate captures that it has never seen, and present the result on Friday.
]

#[
#set par(justify: false)
#grid(
  columns: (auto, 1fr), column-gutter: 12pt, row-gutter: 0.75em,
  text(weight: "bold", fill: teal)[Time],
  [Monday 2~h #sym.dot.c Tuesday 1~h~15~min #sym.dot.c Wednesday 1~h~15~min #sym.dot.c Thursday 2~h #sym.dot.c Friday 10:30–12:00: presentations, about 30~min for your team.],
  text(weight: "bold", fill: teal)[Data],
  [IQ sample files and an SQLite database of the detected bursts, recorded around 1090~MHz with a USRP B210 software-defined radio. Copy them into `iq_recordings/`.],
  text(weight: "bold", fill: teal)[Tools],
  [Python with NumPy, SciPy, matplotlib, scikit-learn. References and AI assistance are allowed.],
  text(weight: "bold", fill: teal)[Environment],
  [#link("https://github.com/securityinmobility/LUMINAi-Challenge")[`github.com/securityinmobility/LUMINAi-Challenge`]. Its README explains the setup.],
  text(weight: "bold", fill: teal)[Result],
  [A classifier, its accuracy on held-out captures, and a presentation with a demo (Task 8).],
  text(weight: "bold", fill: teal)[Contents],
  [@sec-adsb[Sections] to @sec-classifiers[]: background. @sec-plan: week plan. @sec-tasks: tasks. Last page: glossary.],
)
]

// =====================================================================
= ADS-B: aircraft that announce themselves <sec-adsb>
// =====================================================================

An aircraft determines its own position with onboard navigation equipment, typically a satellite navigation receiver. Its transponder periodically broadcasts short reports by radio. Ground stations and nearby equipped aircraft can receive them. This is *Automatic Dependent Surveillance–Broadcast (ADS-B)*. _Automatic_ means that the pilot does not need to initiate each report. _Dependent_ refers to the source of the position estimate: the aircraft supplies it.

#grid(
  columns: (0.85fr, 1fr), column-gutter: 6mm, align: horizon,
  [
    #figure(
      image("images/Screenshot From 2026-12-01 20-47-58.png", width: 100%, alt: "Flight tracking map with aircraft icons around Frankfurt am Main."),
      caption: [Traffic near Frankfurt. © #link("https://www.flightradar24.com/")[Flightradar24 AB].],
    ) <fig-map>
  ],
  [
    *How a track takes shape.* Follow one aircraft icon in @fig-map. A position report helps place it on the map. A velocity report describes its motion, and an identification report can supply its callsign. A tracking service assembles such updates over time. Flightradar24 also draws on other surveillance sources.

    *The address.* The reports used in this lab carry a 24-bit aircraft address. A receiver uses this address to associate different reports with the same aircraft.
  ],
)

*Why look at the waveform?* The address is ordinary message content: the transmitter simply states it. ADS-B reports are neither encrypted nor authenticated, so the content alone cannot prove which device sent a report. This lab therefore ignores what a report _says_ and asks whether the way it was _transmitted_ gives the sender away.

// =====================================================================
= The signal: from bits to pulses <sec-signal>
// =====================================================================

Each report travels as one short radio *burst* on 1090~MHz, a channel that many aircraft share. The reports in this lab are *extended squitters* (downlink format 17, short *DF17*). A squitter is an unsolicited transmission: the aircraft sends it without being asked. A DF17 burst lasts 120~µs and has two parts (@fig-frame).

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
      bracket[Classifier input],
      grid.cell(colspan: 5, bracket[Data block: 112 bits in 112 µs. Your labels come from here.]),
    )
  },
  caption: [Structure of a DF17 burst. Field widths are not to scale.],
) <fig-frame>

*Preamble (first 8~µs).* Four pulses, each 0.5~µs long, begin at 0, 1, 3.5 and 4.5~µs. A receiver can look for this distinctive spacing to locate the start of a frame. Every DF17 transmitter uses the same preamble, which gives you a common waveform to compare across aircraft.

*Data block (next 112~µs).* Each microsecond conveys one bit. This part contains the aircraft address that you use to label your examples. Your classifier sees only the preceding 8~µs, so it must draw its evidence from how the pulses were received.

== How a bit becomes a pulse

The data block uses *binary pulse-position modulation (PPM)*. Each 1~µs bit interval contains exactly one 0.5~µs pulse. A 1 puts the pulse in the first half of the interval, and a 0 puts it in the second half. @fig-ppm applies this rule to the bit sequence `1010`.

#figure(
  image("images/adsb-ppm-waveform.svg", width: 72%, alt: "The bit sequence 1010 produces high intervals from 0 to 0.5, 1.5 to 2.5, and 3.5 to 4 microseconds. The two middle half-microsecond pulses touch."),
  caption: [Ideal PPM baseband envelope. Solid vertical dividers mark bit boundaries. Dashed dividers mark the halfway point of each bit. The pulses for the middle `01` are contiguous and appear as one 1~µs pulse. The example starts at a data bit boundary and does not show the preamble.],
) <fig-ppm>

The on/off pattern in @fig-ppm is the *baseband envelope*. During each on interval the transmitter emits a burst of the 1090~MHz *carrier* wave. During each off interval it is silent. The bit value is determined only by the position of the pulse.

// =====================================================================
= What the receiver records <sec-receiver>
// =====================================================================

== IQ samples

The lab receiver is a USRP B210 *software-defined radio (SDR)*: its hardware tunes to a frequency band and digitizes it, and all further processing happens in software. For this lab it recorded the full band around 1090~MHz at 4 million complex samples per second (4~MS/s). The 8~µs preamble therefore spans 32 samples.

Each sample is one complex number $x = I + j Q$, called an *IQ sample*. Engineers write $j$ for the imaginary unit, and so does Python (`1j`). Two quantities derived from a sample matter in this lab:

- The *magnitude* $abs(x) = sqrt(I^2 + Q^2)$ is the signal strength at that instant. Plotted over time, it shows the pulses.
- The *phase* is the angle of $x$ in the complex plane.

*Frequency* is the number of cycles per second, measured in hertz (Hz). A tuned receiver expresses nearby frequencies as offsets from its center frequency: a signal at exactly 1090~MHz appears at 0~Hz, and a signal at 1091~MHz appears at +1~MHz. At 4~MS/s the recording covers offsets from −2 to +2~MHz.

== Two views of the same samples

*Time domain.* Plot the sample values or their magnitude against time to locate a burst and to measure its pulse spacing.

*Frequency domain.* A Fourier transform expresses a time window as frequency components. A magnitude or power *spectrum* shows where the signal's energy lies. A *waterfall* displays the spectra of consecutive short time windows as rows, with color indicating power.

@fig-iq shows a single DF17 burst in both views.

#figure(
  image("images/adsb-iq-example.svg", width: 95%, alt: "Left: a waterfall of the burst with time running downward. Right: measured IQ magnitude and the ideal four-pulse preamble on a microsecond time axis."),
  caption: [One DF17 burst, seen twice. _Left:_ the waterfall shows power across the receiver's band, centered at 1090~MHz. Time increases downward, and the burst is the bright band of 120~µs. _Right:_ the start of the same burst in the time domain, with time increasing to the right. The dashed line is the ideal preamble. The pulses after 8~µs already belong to the data block.],
) <fig-iq>

// =====================================================================
= RF fingerprinting <sec-fingerprinting>
// =====================================================================

Every DF17 transmitter is meant to send the same ideal preamble. The idea behind *RF fingerprinting* is that real hardware deviates slightly from the ideal, each device in its own way, and that measurements of the received waveform can therefore distinguish transmitters. The fixed preamble provides a common segment for comparison. Candidate measurements include:

- *pulse shape*, for example how the four pulses rise, fall and compare in height,
- *spectral shape*, meaning how the signal power is distributed across frequency,
- *relative phase*, meaning how the phase changes from one preamble pulse to the next.

#figure(
  image("images/adsb-preamble-comparison.svg", width: 100%, alt: "Two plots of normalized IQ magnitude over the 8 microsecond preamble, one per aircraft."),
  caption: [Recorded preambles from two aircraft. Each trace is normalized to its own peak magnitude. Compare the pulse shapes.],
) <fig-two>

#callout(fill: tint-amber)[Be skeptical.][
  The transmitter is not the only influence. Receiver response, propagation and noise also affect these measurements. The two traces in @fig-two differ, but one pair of bursts proves nothing. Test whether an observed difference recurs across multiple bursts.
]

// =====================================================================
= Classifiers in brief <sec-classifiers>
// =====================================================================

A classifier maps a *feature vector*, a list of numbers that describes one burst, to a predicted class. Here the class is the sending aircraft. A *feature* is one numerical input to the classifier. You can use the aligned preamble samples directly as features, or derive measurements from each burst. The classifier learns from *labeled* examples: bursts whose sender is known.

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
      stage([Prepare], [Align preamble], tint-violet), next,
      stage([Measure], [Build a feature vector], tint-violet), next,
      stage([Classify], [Predict sender], tint-amber),
    )
    v(3pt)
    block(width: 100%, radius: 5pt, fill: tint-grey, inset: 7pt, align(left, text(size: 9pt)[
      *Training* #h(6pt) features + sender labels from the database → fit the classifier \
      *Prediction* #h(6pt) features of a new burst → fitted classifier → predicted sender
    ]))
  },
  caption: [Classification pipeline. The recordings and the burst detections already exist. The fitted model predicts the transmitter from the features of a new burst.],
) <fig-pipeline>

Two lightweight classifiers to start with:

- *k-nearest neighbors (k-NN)* predicts the sender by voting among the $k$ most similar labeled examples. Candidate inputs include normalized preamble magnitudes and pulse-shape measurements.
- *Support vector machines (SVMs)* learn a boundary between classes. An #link("https://www.mdpi.com/2226-4310/11/3/235")[ADS-B fingerprinting study] used power spectral density, a description of how signal power is distributed across frequency, as input to an SVM.

For a phase-based approach, investigate the relative phase across the four fixed preamble pulses. A #link("https://www.mdpi.com/2226-4310/4/4/51")[study of ADS-B carrier phase patterns] measured phase at the data pulses, whose positions must be decoded first. The preamble positions are known in advance.

#text(size: 9pt)[
  *Further reading.*
  #link("https://www.faa.gov/air_traffic/technology/equipadsb/capabilities/ins_outs")[FAA overview of ADS-B] #sym.dot.c
  #link("https://studylib.net/doc/28018765/annex-10-volume-iv")[ICAO Annex 10, Volume IV], §§ 3.1.2.2.4–3.1.2.2.5.1.2 and 3.1.2.3.1.2, Figure 3-6 #sym.dot.c
  #link("https://www.mdpi.com/2226-4310/11/3/235")[ADS-B fingerprinting with spectral features and SVM] #sym.dot.c
  #link("https://www.mdpi.com/2226-4310/4/4/51")[ADS-B carrier phase patterns]
]

// =====================================================================
#pagebreak(weak: true)
= Week plan and teamwork <sec-plan>
// =====================================================================

You work as one team of five. Some tasks do not depend on each other, so the team can split up and work in parallel. The plan below is a suggestion. The Monday checkpoint and Friday's presentation are fixed.

#figure(
  kind: table,
  {
    set par(justify: false)
    set text(size: 9pt)
    table(
      columns: (auto, 1.45fr, 1fr),
      align: left + top,
      table.header([*Day*], [*Who does what*], [*Done by the end of the day*]),
      [*Monday* \ 2~h],
      [The instructor introduces the topic (Sections 1–5). Everyone sets up the repository on their own laptop as its README describes and does Task 1. Task 2 in pairs. Last 20 min: agree on the dataset file (see below) and assign Tuesday's roles.],
      [Everyone has passed the Task 1 checkpoint. Task 2 is answered.],
      [*Tuesday* \ 1~h~15~min],
      [3 people: Task 3. 2 people: Task 4, which needs only the recording times, not the preambles. The instructor explains Part C (10 min).],
      [The dataset file exists. Every recording has a group number.],
      [*Wednesday* \ 1~h~15~min],
      [Everyone: Task 5 (20 min). Then 2 people: Task 6. 2 people: evaluation code for accuracy, baseline and confusion matrix, tested on dummy predictions. 1 person: compare the preambles of each aircraft on training data, as groundwork for Thursday.],
      [The split table is filled in. You have the 1-NN accuracy and the baseline accuracy.],
      [*Thursday* \ 2~h],
      [2 + 2 people: one improvement idea each (Task 7). 1 person: demo script and slide outline. Then together: choose the final model, compute its held-out results, finish the slides and do a dry run.],
      [Final model with confusion matrix. The demo runs. The slides are ready.],
      [*Friday* \ 10:30–12:00],
      [Group presentation (Task 8), about 30 min. Each team member presents one part.],
      [Task 8 checklist complete.],
    )
  },
  caption: [Suggested week plan for a team of five.],
) <tab-plan>

*Working as one team.*

- *One code base.* Keep all code in the repository named on page 1.
- *One dataset file.* Agree on Monday on the file that Task 3 writes and everyone else reads, for example `preambles.npz` with the preambles, their labels and their recording IDs. Add the group numbers on Wednesday. The file stays out of git: commit the code that writes it, and everyone creates the file on their own machine.
- *One owner per result.* Each team member owns one result of the week and presents it on Friday.

// =====================================================================
= Tasks <sec-tasks>
// =====================================================================

Work through the tasks in order. They say _what_ to build. How you implement it is up to you. Each task ends with a _Done when_ line so that you can check yourself.

#callout(fill: tint-amber)[Ground rule: predict from the preamble only.][
  Use only the 32 complex samples of the fixed preamble to produce prediction features. Message contents, addresses, filenames and timestamps are reserved for selecting, locating, labeling and grouping examples. The reason: the data block states the sender's address. A model that reads it performs a lookup and has learned nothing about the transmitter.
]

#callout(fill: tint-amber)[Never transmit.][
  The B210 can also transmit. Never transmit with it. 1090~MHz carries live air traffic surveillance: transmitting there disturbs it and is prohibited without an authorization. This challenge needs only the recordings.
]

#part[Part A · Meet the signal]

#task(1, [Read one preamble from disk], tag: [Monday checkpoint])[
  Run the following code from the root of the repository. It looks up detection 10 in the database, converts its timestamp into a sample index, and reads the 32 samples of its preamble.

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

  # seconds since the start of the file, times samples per second
  index = round((t - start) * rate)
  # each sample occupies 8 bytes, so sample number `index` starts at byte 8 * index
  iq = np.fromfile(root / name, dtype="<c8", count=32, offset=8 * index)
  ```

  *What the code relies on.* The table `recordings` has one row per IQ file, and `detections` has one row per detected burst, linked by `recording_id`. The IQ files have no header. Each sample occupies eight bytes: a little-endian float32 for I followed by a float32 for Q. NumPy calls this type `<c8`.

  *Pitfall.* The database field `sample_offset` counts from the beginning of the receiver stream. The index computed above counts from the beginning of the file, which is what you need for reading.

  #done[the file-relative `index` is 51,604,714 and `iq` holds 32 complex numbers.]
]

#task(2, [Plot the preamble and read the trace])[
  + Plot `np.abs(iq)` against `np.arange(32) * 1e6 / rate`. The horizontal axis is then time in microseconds.
  + Mark the expected pulse starts at 0, 1, 3.5 and 4.5~µs.
  + Compare your trace with @fig-iq and explain one difference from the ideal pulses.
  + At 4~MS/s, how many samples span one 0.5~µs pulse? Use your answer to explain why an edge in the measured trace can look less sharp than the ideal edge.

  #done[you have the plot with the four marks and can answer the questions in steps 3 and 4.]
]

#part[Part B · Build the dataset]

#task(3, [Collect labeled preambles])[
  Turn the database into a dataset with one example per detected burst.

  - *Example.* One indexed detection gives one example. Locate it as in Task 1 and read its 32 preamble samples. Other bursts in the same file may come from other aircraft, so rely on the indexed detections.
  - *Label.* Join the tables as in Task 1 and use the linked `recordings.icao` as the sender label.
  - *Filter.* Keep only downlink format 17 (DF17) detections. Their stored hex message has 28 characters, which is 112 bits. Its first byte, converted to an integer and shifted right by three bits, equals 17. The shift removes the three capability bits and leaves the 5-bit format field (@fig-frame).
  - *Label check.* In a DF17 message, hex characters 3–8 hold the aircraft address. Compare them with `recordings.icao`, ignoring upper and lower case. Count the detections where they differ and leave them out.
  - *Bookkeeping.* Remember which recording each example came from. You need this in Task 4.

  *Tip.* Look at the database schema before you write queries. The query `SELECT sql FROM sqlite_master` lists it.

  #done[you hold the preambles of all DF17 detections with one checked label each, and you can say how many examples each aircraft contributes and how many detections you left out.]
]

#part[Part C · Split by capture]

A random split into training and test data is not enough here. Bursts from one capture were received close together in time, and overlapping files cover the same moments. If such bursts land on both sides, the test mainly shows that the model recognizes a capture it has already seen. Whole groups of captures therefore go to one side.

#task(4, [Group overlapping captures])[
  + Take the capture interval of every recording, from `start_time` to `end_time`, and sort the intervals by `start_time`.
  + Walk through the sorted list and keep a running maximum of `end_time`. Start a new group when the next capture starts at or after that maximum. Otherwise the capture joins the current group.

  This keeps chains of overlapping files together, including files labeled with different addresses (@fig-groups).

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
    caption: [Grouping by time. File 3 overlaps file 2 but not file 1. The running maximum of `end_time` still keeps all three in one group. File 4 starts after that maximum and opens a new group.],
  ) <fig-groups>

  #done[every recording has a group number and no two groups overlap in time.]
]

#task(5, [Choose aircraft and split the groups])[
  + Choose at least two aircraft that have examples in multiple groups.
  + Assign whole groups to training or test so that each chosen aircraft appears on both sides.
  + Record the burst and group counts per aircraft for each side.

  #table(
    columns: (2.2fr, 1fr, 1fr, 1fr, 1fr),
    rows: (auto, auto, 17pt, 17pt, 17pt),
    align: center + horizon,
    table.header(
      table.cell(rowspan: 2, align: left + horizon)[*Aircraft address*],
      table.cell(colspan: 2)[*Training*],
      table.cell(colspan: 2)[*Test*],
      [Groups], [Bursts], [Groups], [Bursts],
    ),
    ..range(15).map(_ => []),
  )

  #done[the table is filled in and no group appears on both sides.]
]

#part[Part D · Classify]

#task(6, [Train a first model])[
  Start simple, so that the whole pipeline works from end to end before you refine anything.

  - *Features.* Take the magnitude of each preamble and divide each nonzero trace by its peak. The comparison then depends on the shape of the pulses and not on how strongly the burst arrived.
  - *Model.* One-nearest-neighbor classification: a test burst receives the label of the most similar training burst.
  - *Evaluation.* Predict every burst in the held-out groups. *Accuracy* is the fraction of bursts predicted correctly. Compare it with a *baseline*: the accuracy of always predicting the most frequent training aircraft. A model that does not beat this baseline has not learned to tell the transmitters apart.

  #done[you can state two numbers for the held-out groups: the model accuracy and the baseline accuracy.]
]

#task(7, [Improve the model])[
  Now try to do better than the first model. Starting points are the measurements in @sec-fingerprinting and the classifiers in @sec-classifiers.

  Make feature and model choices using training data alone. The held-out groups are for the final measurement. If you tune your choices on them, the reported accuracy flatters the model. If you try several ideas in parallel, compare them on the training groups only: train on all training groups but one, test on the one left out, and repeat for each training group. Then evaluate only the chosen model on the held-out groups.

  For your final model, compute a *confusion matrix* labeled by aircraft: a table that counts for each recorded aircraft (rows) how often each aircraft was predicted (columns). Correct predictions lie on the diagonal.

  #done[you have the accuracy, the baseline accuracy and the confusion matrix of your final model on the held-out groups.]
]

#part[Part E · Present]

#task(8, [Friday group presentation])[
  You have about 30 minutes in Friday's session (10:30–12:00). Your presentation contains the following.

  #checklist(
    [A prediction on a held-out B210 recording, demonstrated in a live terminal session or a recorded video.],
    [The preamble that you used for this prediction.],
    [An explanation of your features.],
    [The recorded label, revealed after predicting.],
    [Your split counts (the table from Task 5).],
    [Both accuracies: your model and the baseline.],
    [The confusion matrix labeled by aircraft (rows = recorded, columns = predicted).],
    [A discussion of one error or limitation and of what you would measure next.],
  )
]

// =====================================================================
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
      / Preamble: The fixed first 8~µs of a burst, made of four 0.5~µs pulses. The only input of your classifier.
      / DF17, extended squitter: The unsolicited 112-bit report type used in this lab.
      / Aircraft address: 24-bit number carried in each report. Stored as `icao` in the database and used as the label.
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
      / Label: The known class of an example. Here: the aircraft address.
      / Held-out data: Examples kept apart from training and from all design choices, used for the final test.
      / Baseline: A trivial predictor that serves as a yardstick. Here: always the most frequent training aircraft.
      / Confusion matrix: Table of counts with recorded classes as rows and predicted classes as columns.
    ],
  )
}
