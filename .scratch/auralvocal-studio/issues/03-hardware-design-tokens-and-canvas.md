# 03: Hardware Design Tokens and 60FPS Canvas Views

**What to build:** An industrial DAW-inspired hardware design system featuring dark obsidian surfaces, LED status badges, tactile pad buttons, an instantaneous cents gauge bar, and a 60FPS real-time pitch trace oscilloscope canvas.

**Blocked by:** 01: Acoustic Math and Algorithmic Synthesis Engine

**Status:** ready-for-agent

- [ ] `AvsTheme` provides exact color tokens (`studioVoidBg`, `rackChassisSurface`, `oscilloscopeWellBg`, `auralCyan`, `vocalCoral`, `pitchLockedEmerald`) and monospaced anti-jitter typography.
- [ ] `AvsRackPanelView` renders a recessed metallic chassis with 1pt border stroke and optional corner screws.
- [ ] `AvsLedBadgeView` renders pill-shaped status badges with glowing colored LED indicator dots.
- [ ] `AvsHardwarePadButton` animates smooth tactile spring scaling on touch down with haptic feedback.
- [ ] `AvsCentsGaugeBarView` renders real-time needle deflection between -50c and +50c with green safe-zone illumination when within ±35 cents.
- [ ] `RealTimePitchCanvasView` renders target pitch rail rectangles in 3 visual states (completed emerald, active cyan, pending gray) and draws a continuous 60FPS coral vocal fundamental frequency curve.
