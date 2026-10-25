import UIKit

// MARK: - Instantaneous Cents Deviation Gauge Bar
public final class AvsCentsGaugeBarView: UIView {
    private let trackView = UIView()
    private let safeZoneView = UIView()
    private let centerTickView = UIView()
    private let needleIndicator = UIView()
    private let leftLabel = UILabel()
    private let centerLabel = UILabel()
    private let rightLabel = UILabel()
    private var needleCenterXConstraint: NSLayoutConstraint!
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupGaugeHierarchy()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupGaugeHierarchy() {
        backgroundColor = AvsTheme.rackChassisSurface
        layer.cornerRadius = 10
        layer.borderWidth = 1.0
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        
        [trackView, safeZoneView, centerTickView, needleIndicator, leftLabel, centerLabel, rightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        
        trackView.backgroundColor = AvsTheme.rackElevatedControl
        trackView.layer.cornerRadius = 3
        
        safeZoneView.backgroundColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.25)
        safeZoneView.layer.cornerRadius = 3
        
        centerTickView.backgroundColor = AvsTheme.textSecondary
        
        needleIndicator.backgroundColor = AvsTheme.auralCyan
        needleIndicator.layer.cornerRadius = 6
        
        leftLabel.text = "-50c (Flat)"
        centerLabel.text = "0c Pitch Center"
        rightLabel.text = "+50c (Sharp)"
        [leftLabel, centerLabel, rightLabel].forEach {
            $0.font = AvsTheme.telemetryMonoFont
            $0.textColor = AvsTheme.textSecondary
        }
        
        needleCenterXConstraint = needleIndicator.centerXAnchor.constraint(equalTo: trackView.centerXAnchor, constant: 0)
        
        NSLayoutConstraint.activate([
            trackView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            trackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            trackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            trackView.heightAnchor.constraint(equalToConstant: 8),
            
            safeZoneView.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            safeZoneView.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            safeZoneView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: 0.45),
            safeZoneView.heightAnchor.constraint(equalToConstant: 8),
            
            centerTickView.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            centerTickView.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            centerTickView.widthAnchor.constraint(equalToConstant: 2),
            centerTickView.heightAnchor.constraint(equalToConstant: 14),
            
            needleIndicator.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            needleCenterXConstraint,
            needleIndicator.widthAnchor.constraint(equalToConstant: 12),
            needleIndicator.heightAnchor.constraint(equalToConstant: 12),
            
            leftLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            leftLabel.leadingAnchor.constraint(equalTo: trackView.leadingAnchor),
            
            centerLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            centerLabel.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            
            rightLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            rightLabel.trailingAnchor.constraint(equalTo: trackView.trailingAnchor)
        ])
    }
    
    public func updateCents(_ cents: Float?, isMatched: Bool) {
        guard let c = cents, trackView.bounds.width > 0 else {
            needleCenterXConstraint.constant = 0
            needleIndicator.backgroundColor = AvsTheme.textMuted
            centerLabel.text = "0c Pitch Center"
            return
        }
        let clamped = max(-50.0, min(50.0, CGFloat(c)))
        let maxOffset = (trackView.bounds.width / 2.0) - 6.0
        needleCenterXConstraint.constant = (clamped / 50.0) * maxOffset
        needleIndicator.backgroundColor = isMatched ? AvsTheme.pitchLockedEmerald : AvsTheme.vocalCoral
        centerLabel.text = String(format: "%+.0fc %@", c, isMatched ? "IN TUNE ✓" : "ADJUSTING")
        UIView.animate(withDuration: 0.05) {
            self.layoutIfNeeded()
        }
    }
}

// MARK: - 60FPS Real-Time Pitch Canvas & Target Rails
public final class RealTimePitchCanvasView: UIView {
    private let gridLayer = CAShapeLayer()
    private let completedTrackLayer = CAShapeLayer()
    private let activeTrackLayer = CAShapeLayer()
    private let pendingTrackLayer = CAShapeLayer()
    private let vocalTraceLayer = CAShapeLayer()
    private var noteAxisLabels: [UILabel] = []
    
    private var targetNotes: [Int] = [60, 64]
    private var activeTargetIndex: Int = 0
    private var pitchHistory: [CGFloat] = []
    private let maxHistoryPoints = 110
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = AvsTheme.oscilloscopeWellBg
        layer.cornerRadius = 14
        layer.borderWidth = 1.0
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        clipsToBounds = true
        
        gridLayer.strokeColor = UIColor(white: 1.0, alpha: 0.08).cgColor
        gridLayer.lineWidth = 1.0
        gridLayer.lineDashPattern = [4, 4]
        layer.addSublayer(gridLayer)
        
        // Completed locked target blocks (Emerald)
        completedTrackLayer.fillColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.38).cgColor
        completedTrackLayer.strokeColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.95).cgColor
        completedTrackLayer.lineWidth = 2.0
        layer.addSublayer(completedTrackLayer)
        
        // Currently active target block (Cyan)
        activeTrackLayer.fillColor = AvsTheme.auralCyan.withAlphaComponent(0.22).cgColor
        activeTrackLayer.strokeColor = AvsTheme.auralCyan.cgColor
        activeTrackLayer.lineWidth = 2.5
        layer.addSublayer(activeTrackLayer)
        
        // Pending target blocks (Muted Gray)
        pendingTrackLayer.fillColor = UIColor(white: 0.25, alpha: 0.20).cgColor
        pendingTrackLayer.strokeColor = UIColor(white: 0.45, alpha: 0.50).cgColor
        pendingTrackLayer.lineWidth = 1.2
        layer.addSublayer(pendingTrackLayer)
        
        // 60FPS Vocal fundamental frequency curve (Coral)
        vocalTraceLayer.fillColor = UIColor.clear.cgColor
        vocalTraceLayer.strokeColor = AvsTheme.vocalCoral.cgColor
        vocalTraceLayer.lineWidth = 3.0
        vocalTraceLayer.lineCap = .round
        vocalTraceLayer.lineJoin = .round
        layer.addSublayer(vocalTraceLayer)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    public func configureTargets(midiSequence: [Int], currentStepIndex: Int) {
        self.targetNotes = midiSequence
        self.activeTargetIndex = currentStepIndex
        rebuildAxisLabels()
        setNeedsLayout()
    }
    
    private func rebuildAxisLabels() {
        noteAxisLabels.forEach { $0.removeFromSuperview() }
        noteAxisLabels.removeAll()
        let uniqueMidis = Array(Set(targetNotes)).sorted()
        for midi in uniqueMidis {
            let lbl = UILabel()
            lbl.text = AcousticMath.noteName(forMidi: midi)
            lbl.font = AvsTheme.moduleHeaderFont
            lbl.textColor = AvsTheme.textSecondary
            addSubview(lbl)
            noteAxisLabels.append(lbl)
        }
    }
    
    public func appendDetectedMidiFloat(_ exactMidi: CGFloat?) {
        if let val = exactMidi {
            pitchHistory.append(val)
        } else if let last = pitchHistory.last {
            pitchHistory.append(last)
        }
        if pitchHistory.count > maxHistoryPoints {
            pitchHistory.removeFirst()
        }
        redrawCanvas()
    }
    
    public func resetTrace() {
        pitchHistory.removeAll()
        vocalTraceLayer.path = nil
        redrawCanvas()
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        redrawCanvas()
    }
    
    private func redrawCanvas() {
        guard bounds.width > 10, bounds.height > 10, !targetNotes.isEmpty else { return }
        let minMidi = CGFloat((targetNotes.min() ?? 60) - 3)
        let maxMidi = CGFloat((targetNotes.max() ?? 64) + 3)
        let midiSpan = max(6.0, maxMidi - minMidi)
        let leftAxisPadding: CGFloat = 38.0
        let plotWidth = bounds.width - leftAxisPadding
        
        let gridPath = UIBezierPath()
        let uniqueMidis = Array(Set(targetNotes)).sorted()
        for (i, midi) in uniqueMidis.enumerated() {
            let normalizedY = 1.0 - ((CGFloat(midi) - minMidi) / midiSpan)
            let y = normalizedY * bounds.height
            gridPath.move(to: CGPoint(x: leftAxisPadding, y: y))
            gridPath.addLine(to: CGPoint(x: bounds.width, y: y))
            if i < noteAxisLabels.count {
                noteAxisLabels[i].frame = CGRect(x: 6, y: y - 8, width: 32, height: 16)
            }
        }
        gridLayer.path = gridPath.cgPath
        
        let completedPath = UIBezierPath()
        let activePath = UIBezierPath()
        let pendingPath = UIBezierPath()
        let segmentWidth = plotWidth / CGFloat(targetNotes.count)
        
        for (idx, midi) in targetNotes.enumerated() {
            let normalizedY = 1.0 - ((CGFloat(midi) - minMidi) / midiSpan)
            let centerY = normalizedY * bounds.height
            let rect = CGRect(
                x: leftAxisPadding + CGFloat(idx) * segmentWidth + 6,
                y: centerY - 15,
                width: segmentWidth - 12,
                height: 30
            )
            let rounded = UIBezierPath(roundedRect: rect, cornerRadius: 6)
            if idx < activeTargetIndex {
                completedPath.append(rounded)
            } else if idx == activeTargetIndex {
                activePath.append(rounded)
            } else {
                pendingPath.append(rounded)
            }
        }
        completedTrackLayer.path = completedPath.cgPath
        activeTrackLayer.path = activePath.cgPath
        pendingTrackLayer.path = pendingPath.cgPath
        
        guard pitchHistory.count > 1 else {
            vocalTraceLayer.path = nil
            return
        }
        
        let linePath = UIBezierPath()
        let xStep = plotWidth / CGFloat(maxHistoryPoints)
        
        for (idx, pitchVal) in pitchHistory.enumerated() {
            let normalizedY = 1.0 - ((pitchVal - minMidi) / midiSpan)
            let clampedY = max(0, min(bounds.height, normalizedY * bounds.height))
            let x = leftAxisPadding + CGFloat(idx) * xStep
            if idx == 0 {
                linePath.move(to: CGPoint(x: x, y: clampedY))
            } else {
                linePath.addLine(to: CGPoint(x: x, y: clampedY))
            }
        }
        vocalTraceLayer.path = linePath.cgPath
    }
}
