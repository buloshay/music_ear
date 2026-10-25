# 08: Vocal Pitch Sandbox and Discrepancy Analytics Tabs

**What to build:** Tab 2 (`ListenSingMatrixVC`) skill tree nodes, Tab 3 (`VocalPitchSandboxVC`) free vocal gym with 5-tone scale transposer and live tracking, and Tab 4 (`AcousticProfileAnalyticsVC`) ear-vs-voice discrepancy diagnostic matrix with 1-click targeted remediation.

**Blocked by:** 07: Studio Dashboard and Tab Navigation Shell

**Status:** done

- [x] Tab 2 displays a 4-category segment bar and skill tree cards with Passed, Active, and Locked statuses that push into sessions.
- [x] Tab 3 allows transposing a 5-tone warm-up scale up/down by semitones, playing accompaniment, and tracking voice pitch on the oscilloscope canvas.
- [x] Tab 4 renders rows showing Ear Accuracy % vs. Voice Hit % and average cents error from persistent telemetry.
- [x] Rows with an ear-to-voice gap $\ge 18\%$ display a warning tag (`⚠ Ear > Voice Gap`).
- [x] A primary CTA button "Launch 5-Min Target Discrepancy Drill" generates a targeted session focusing on diagnosed weak items.
