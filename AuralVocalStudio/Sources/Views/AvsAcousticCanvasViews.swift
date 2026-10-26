import UIKit

// MARK: - Instantaneous Cents Deviation Gauge Bar
public final class AvsCentsGaugeBarView: UIView {
    public private(set) var trackView = UIView()
    public private(set) var safeZoneView = UIView()
    public private(set) var centerTickView = UIView()
    public private(set) var needleIndicator = UIView()
    public private(set) var leftLabel = UILabel()
    public private(set) var centerLabel = UILabel()
    public private(set) var rightLabel = UILabel()
    public private(set) var needleCenterXConstraint: NSLayoutConstraint!
    
    public private(set) var currentCents: Float?
    public private(set) var isWithinSafeZone: Bool = false
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupGaugeHierarchy()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupGaugeHierarchy() {
        backgroundColor = AvsTheme.obsidianSurface
        layer.cornerRadius = AvsTheme.cornerRadiusMd
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        clipsToBounds = false
        
        [trackView, safeZoneView, centerTickView, needleIndicator, leftLabel, centerLabel, rightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        
        trackView.backgroundColor = AvsTheme.obsidianVoid
        trackView.layer.cornerRadius = 4
        
        // Initial dimmed safe-zone state (±35 cents)
        safeZoneView.backgroundColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.20)
        safeZoneView.layer.cornerRadius = 4
        safeZoneView.layer.shadowOffset = .zero
        safeZoneView.layer.shadowOpacity = 0.0
        
        centerTickView.backgroundColor = AvsTheme.textSecondary
        centerTickView.layer.cornerRadius = 1
        
        needleIndicator.backgroundColor = AvsTheme.textMuted
        needleIndicator.layer.cornerRadius = 6
        needleIndicator.layer.shadowOffset = .zero
        needleIndicator.layer.shadowRadius = 4
        needleIndicator.layer.shadowOpacity = 0.0
        
        leftLabel.text = "-50c FLAT"
        centerLabel.text = "0c Pitch Center"
        rightLabel.text = "+50c SHARP"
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
            
            // 70% width corresponds to ±35c out of ±50c total range (70 / 100)
            safeZoneView.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            safeZoneView.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            safeZoneView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: 0.70),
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
    
    public func updateCents(_ cents: Float?, isMatched: Bool, statusOverride: String? = nil) {
        currentCents = cents
        
        guard let c = cents else {
            isWithinSafeZone = false
            needleCenterXConstraint.constant = 0
            needleIndicator.backgroundColor = AvsTheme.textMuted
            needleIndicator.layer.shadowOpacity = 0.0
            centerLabel.text = "0c Pitch Center"
            safeZoneView.backgroundColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.20)
            safeZoneView.layer.shadowOpacity = 0.0
            UIView.animate(withDuration: 0.20, delay: 0, usingSpringWithDamping: 0.70, initialSpringVelocity: 0.50, options: [.beginFromCurrentState, .curveEaseOut], animations: {
                self.layoutIfNeeded()
            }, completion: nil)
            return
        }
        
        // Within ±35 cents illuminates in pitchLockEmerald; dims outside
        isWithinSafeZone = abs(c) <= 35.0
        if isWithinSafeZone {
            safeZoneView.backgroundColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.85)
            safeZoneView.layer.shadowColor = AvsTheme.pitchLockEmerald.cgColor
            safeZoneView.layer.shadowRadius = 6
            safeZoneView.layer.shadowOpacity = 0.85
        } else {
            safeZoneView.backgroundColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.20)
            safeZoneView.layer.shadowOpacity = 0.0
        }
        
        if trackView.bounds.width <= 0 {
            layoutIfNeeded()
        }
        
        let trackWidth = trackView.bounds.width > 0 ? trackView.bounds.width : max(10, bounds.width - 36)
        let maxOffset = max(0, (trackWidth / 2.0) - 6.0)
        let clamped = max(-50.0, min(50.0, CGFloat(c)))
        needleCenterXConstraint.constant = (clamped / 50.0) * maxOffset
        
        if isMatched {
            needleIndicator.backgroundColor = AvsTheme.pitchLockEmerald
            needleIndicator.layer.shadowColor = AvsTheme.pitchLockEmerald.cgColor
            needleIndicator.layer.shadowRadius = 5
            needleIndicator.layer.shadowOpacity = 0.85
            centerLabel.text = statusOverride ?? String(format: "%+.0fc LOCKED ✓", c)
        } else {
            needleIndicator.backgroundColor = AvsTheme.vocalWarmth
            needleIndicator.layer.shadowColor = AvsTheme.vocalWarmth.cgColor
            needleIndicator.layer.shadowRadius = 4
            needleIndicator.layer.shadowOpacity = 0.60
            centerLabel.text = statusOverride ?? String(format: "%+.0fc ADJUSTING", c)
        }
        
        UIView.animate(withDuration: 0.20, delay: 0, usingSpringWithDamping: 0.70, initialSpringVelocity: 0.50, options: [.beginFromCurrentState, .curveEaseOut], animations: {
            self.layoutIfNeeded()
        }, completion: nil)
    }
}

// MARK: - 60FPS Real-Time Pitch Canvas & Target Rails
public final class RealTimePitchCanvasView: UIView {
    public private(set) var gridLayer = CAShapeLayer()
    public private(set) var completedTrackLayer = CAShapeLayer()
    public private(set) var activeTrackLayer = CAShapeLayer()
    public private(set) var pendingTrackLayer = CAShapeLayer()
    public private(set) var vocalTraceLayer = CAShapeLayer()
    public private(set) var leadingParticleLayer = CAShapeLayer()
    public private(set) var noteAxisLabels: [UILabel] = []
    
    public private(set) var targetNotes: [Int] = [60, 64]
    public private(set) var activeTargetIndex: Int = 0
    public private(set) var pitchHistory: [CGFloat?] = []
    public let maxHistoryPoints: Int = 110
    
    private var displayLink: CADisplayLink?
    
    public var isDisplayLinkActive: Bool {
        return displayLink != nil
    }
    
    public func startDisplayLink() {
        guard displayLink == nil else { return }
        let proxy = DisplayLinkProxy(target: self)
        let link = CADisplayLink(target: proxy, selector: #selector(DisplayLinkProxy.onFrame(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }
    
    public func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    public override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startDisplayLink()
        } else {
            stopDisplayLink()
        }
    }
    
    deinit {
        stopDisplayLink()
    }
    
    fileprivate func displayLinkFired(_ link: CADisplayLink) {
        redrawCanvas()
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = AvsTheme.oscilloscopeWellBg
        layer.cornerRadius = AvsTheme.cardCornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        clipsToBounds = true
        
        gridLayer.strokeColor = UIColor(white: 1.0, alpha: 0.08).cgColor
        gridLayer.lineWidth = 1.0
        gridLayer.lineDashPattern = [4, 4]
        layer.addSublayer(gridLayer)
        
        // Completed locked target blocks (Pitch Lock Emerald)
        completedTrackLayer.fillColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.35).cgColor
        completedTrackLayer.strokeColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.95).cgColor
        completedTrackLayer.lineWidth = 2.0
        layer.addSublayer(completedTrackLayer)
        
        // Currently active target block (Aural Phosphor)
        activeTrackLayer.fillColor = AvsTheme.auralPhosphor.withAlphaComponent(0.22).cgColor
        activeTrackLayer.strokeColor = AvsTheme.auralPhosphor.cgColor
        activeTrackLayer.lineWidth = 2.5
        layer.addSublayer(activeTrackLayer)
        
        // Pending target blocks (Muted Gray)
        pendingTrackLayer.fillColor = UIColor(white: 0.25, alpha: 0.20).cgColor
        pendingTrackLayer.strokeColor = UIColor(white: 0.45, alpha: 0.50).cgColor
        pendingTrackLayer.lineWidth = 1.2
        layer.addSublayer(pendingTrackLayer)
        
        // 60FPS Vocal fundamental frequency curve (Vocal Warmth coral)
        vocalTraceLayer.fillColor = UIColor.clear.cgColor
        vocalTraceLayer.strokeColor = AvsTheme.vocalWarmth.cgColor
        vocalTraceLayer.lineWidth = 3.0
        vocalTraceLayer.lineCap = .round
        vocalTraceLayer.lineJoin = .round
        vocalTraceLayer.shadowColor = AvsTheme.vocalWarmth.cgColor
        vocalTraceLayer.shadowRadius = 6.0
        vocalTraceLayer.shadowOpacity = 0.85
        vocalTraceLayer.shadowOffset = .zero
        layer.addSublayer(vocalTraceLayer)
        
        // Glowing leading particle at current pitch position
        leadingParticleLayer.fillColor = AvsTheme.vocalWarmth.cgColor
        leadingParticleLayer.strokeColor = UIColor.white.withAlphaComponent(0.85).cgColor
        leadingParticleLayer.lineWidth = 1.0
        leadingParticleLayer.shadowColor = AvsTheme.vocalWarmth.cgColor
        leadingParticleLayer.shadowRadius = 8.0
        leadingParticleLayer.shadowOpacity = 0.95
        leadingParticleLayer.shadowOffset = .zero
        leadingParticleLayer.isHidden = true
        layer.addSublayer(leadingParticleLayer)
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
            lbl.font = AvsTheme.telemetryMicroMonoFont
            lbl.textColor = AvsTheme.textSecondary
            addSubview(lbl)
            noteAxisLabels.append(lbl)
        }
    }
    
    public func appendDetectedMidiFloat(_ exactMidi: CGFloat?) {
        pitchHistory.append(exactMidi)
        if pitchHistory.count > maxHistoryPoints {
            pitchHistory.removeFirst()
        }
        redrawCanvas()
    }
    
    public func resetTrace() {
        pitchHistory.removeAll()
        vocalTraceLayer.path = nil
        leadingParticleLayer.path = nil
        leadingParticleLayer.isHidden = true
        redrawCanvas()
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        redrawCanvas()
    }
    
    private func redrawCanvas() {
        let currentWidth = bounds.width > 0 ? bounds.width : frame.width
        let currentHeight = bounds.height > 0 ? bounds.height : frame.height
        guard currentWidth > 10, currentHeight > 10, !targetNotes.isEmpty else { return }
        
        let minMidi = CGFloat((targetNotes.min() ?? 60) - 3)
        let maxMidi = CGFloat((targetNotes.max() ?? 64) + 3)
        let midiSpan = max(6.0, maxMidi - minMidi)
        let leftAxisPadding: CGFloat = 38.0
        let plotWidth = currentWidth - leftAxisPadding
        
        let gridPath = UIBezierPath()
        let uniqueMidis = Array(Set(targetNotes)).sorted()
        for (i, midi) in uniqueMidis.enumerated() {
            let normalizedY = 1.0 - ((CGFloat(midi) - minMidi) / midiSpan)
            let y = normalizedY * currentHeight
            gridPath.move(to: CGPoint(x: leftAxisPadding, y: y))
            gridPath.addLine(to: CGPoint(x: currentWidth, y: y))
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
            let centerY = normalizedY * currentHeight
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
            leadingParticleLayer.path = nil
            leadingParticleLayer.isHidden = true
            return
        }
        
        let linePath = UIBezierPath()
        let xStep = plotWidth / CGFloat(maxHistoryPoints)
        var hasDrawnSegment = false
        var currentSegment: [CGPoint] = []
        var lastValidPoint: CGPoint? = nil
        
        func renderSegment() {
            guard currentSegment.count > 0 else { return }
            if currentSegment.count == 1 {
                // single point
            } else if currentSegment.count == 2 {
                linePath.move(to: currentSegment[0])
                linePath.addLine(to: currentSegment[1])
                hasDrawnSegment = true
            } else {
                hasDrawnSegment = true
                linePath.move(to: currentSegment[0])
                for i in 0..<(currentSegment.count - 1) {
                    let p0 = currentSegment[i]
                    let p1 = currentSegment[i + 1]
                    let mid = CGPoint(x: (p0.x + p1.x) / 2.0, y: (p0.y + p1.y) / 2.0)
                    if i == 0 {
                        linePath.addLine(to: mid)
                    } else {
                        linePath.addQuadCurve(to: mid, controlPoint: p0)
                    }
                }
                linePath.addLine(to: currentSegment.last!)
            }
            currentSegment.removeAll()
        }
        
        for (idx, pitchOpt) in pitchHistory.enumerated() {
            guard let pitchVal = pitchOpt else {
                renderSegment()
                continue
            }
            let normalizedY = 1.0 - ((pitchVal - minMidi) / midiSpan)
            let clampedY = max(0, min(currentHeight, normalizedY * currentHeight))
            let x = leftAxisPadding + CGFloat(idx) * xStep
            let pt = CGPoint(x: x, y: clampedY)
            currentSegment.append(pt)
            lastValidPoint = pt
        }
        renderSegment()
        
        vocalTraceLayer.path = hasDrawnSegment ? linePath.cgPath : nil
        
        if let head = lastValidPoint {
            let radius: CGFloat = 4.5
            let particleRect = CGRect(x: head.x - radius, y: head.y - radius, width: radius * 2, height: radius * 2)
            leadingParticleLayer.path = UIBezierPath(ovalIn: particleRect).cgPath
            leadingParticleLayer.isHidden = false
        } else {
            leadingParticleLayer.path = nil
            leadingParticleLayer.isHidden = true
        }
    }
}

// MARK: - CADisplayLink Weak Target Proxy
private final class DisplayLinkProxy {
    private weak var target: RealTimePitchCanvasView?
    
    init(target: RealTimePitchCanvasView) {
        self.target = target
    }
    
    @objc func onFrame(_ link: CADisplayLink) {
        target?.displayLinkFired(link)
    }
}
