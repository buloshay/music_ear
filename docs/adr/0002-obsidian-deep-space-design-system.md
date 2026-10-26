# ADR 0002: Obsidian Deep Space OLED Design System and Tactile Pad Floor

To modernize AuralVocal Studio from retro skeuomorphic industrial hardware aesthetics into a professional Apple-grade acoustic workstation, we decided to transition the entire visual system to the **Obsidian Deep Space OLED** architecture, eliminate legacy skeuomorphic corner screws and unblurred bezels, adopt native iOS dark materials (`UIBlurEffect(style: .systemUltraThinMaterialDark)`), enforce a strict two-pole signal system (Aural Phosphor `#00F5D4` and Vocal Warmth `#FF5E6C`), and mandate an ergonomic touch target floor ($\ge 50\text{pt}$ controls, $54\text{pt}$ primary CTAs).

### Considered Options
- **Retain Skeuomorphic Hardware Chassis (Corner Screws & Flat Metal Bezels)**: Retaining physical corner screw layers and unblurred `#131722` bezels felt heavy and visually dated on modern OLED displays, clashing with Apple Human Interface Guidelines and failing to provide tactile depth under studio lighting conditions.
- **Generic iOS System Gray Styling**: Fast to implement using standard system colors, but lacks the specialized digital audio workstation (DAW) professional identity needed for serious vocalists and conservatory students.
- **Obsidian Deep Space OLED Architecture**: Combines deep multi-tier OLED grays (`#08090C` void, `#111318` frosted surface, `#1A1D24` elevated, `#242834` pressed) with `systemUltraThinMaterialDark` blur, 0.5pt subtle white inner glow hairlines (`rgba(255, 255, 255, 0.08)`), two-pole luminous acoustic signal accents, and high-contrast typographic hierarchy (SF Pro display + SF Mono telemetry).

### Consequences
- Eliminates mechanical corner screw layers and unblurred borders across all card views (`AvsRackPanelView` replaced or refactored into `AvsObsidianCardView`).
- Replaces legacy `#00F2FE` cyan and `#FF5E62` coral with calibrated `#00F5D4` Aural Phosphor and `#FF5E6C` Vocal Warmth for strict auditory vs. vocal motor semantic distinction.
- Requires updating AutoLayout constraints across all view controllers to guarantee $\ge 50\text{pt}$ button heights and $54\text{pt}$ primary action CTAs.
- Ensures zero layout jitter by restricting monospaced SF Mono strictly to numeric telemetry, cents deviation, note names, and frequency displays.
