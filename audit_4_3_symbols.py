#!/usr/bin/env python3
"""
AuralVocal Studio - Anti-4.3 Codebase & Binary Audit Tool
Checks:
1. Zero SwiftUI references or legacy high-risk identifiers in .swift source files.
2. Zero bundled static audio files (.wav, .mp3) in the bundle, assets, or project tree.
"""

import os
import re
import sys

LEGACY_FORBIDDEN_IDENTIFIERS = [
    "SwiftUI", "AudioManager", "SoundPlayer", "QuizManager", "QuestionModel",
    "IntervalView", "ChordView", "MelodyView", "NoteView",
    "ScoreManager", "SettingView", "BaseViewModel", "VocalPitchManager"
]

FORBIDDEN_AUDIO_EXTENSIONS = [".wav", ".mp3"]

IGNORED_DIRS = {".git", ".worktrees", "DerivedData", "build", ".build"}

def audit_project_directory(root_dir="."):
    risk_count = 0
    scanned_swift_files = 0
    scanned_total_files = 0

    # 1. Audit .swift source files and check for static audio assets
    for subdir, dirs, files in os.walk(root_dir):
        # Skip ignored directories
        dirs[:] = [d for d in dirs if d not in IGNORED_DIRS]

        for file in files:
            scanned_total_files += 1
            filepath = os.path.join(subdir, file)
            _, ext = os.path.splitext(file.lower())

            # Check for static audio files (.wav, .mp3)
            if ext in FORBIDDEN_AUDIO_EXTENSIONS:
                print(f"[🚨 4.3 风险警报] 检测到静态音频资源文件: {filepath}")
                risk_count += 1

            # Check .swift files for forbidden identifiers
            if file.endswith(".swift"):
                scanned_swift_files += 1
                try:
                    with open(filepath, "r", encoding="utf-8") as f:
                        content = f.read()
                    for token in LEGACY_FORBIDDEN_IDENTIFIERS:
                        if re.search(rf"\b{token}\b", content):
                            print(f"[🚨 4.3 风险警报] {filepath} 中发现旧版残留符号: {token}")
                            risk_count += 1
                except Exception as e:
                    print(f"[⚠️ 读取错误] 无法读取文件 {filepath}: {e}")
                    risk_count += 1

    print(f"--- 审计统计: 扫描了 {scanned_swift_files} 个 Swift 文件，共 {scanned_total_files} 个文件 ---")

    if risk_count == 0:
        print("[✓ 审计通过] / [✓ Audit Passed] 工程中未检测到任何 SwiftUI 依赖、旧版高危类名或静态音频文件！")
        return 0
    else:
        print(f"[✗ 审计失败] 共检测到 {risk_count} 处 4.3 潜在风险！")
        return 1

if __name__ == "__main__":
    target_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    sys.exit(audit_project_directory(target_dir))
