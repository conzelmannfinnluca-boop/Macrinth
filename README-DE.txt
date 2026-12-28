MACRINTH 0.1 BLUE – INTEL-BUILD-KIT
====================================
Ein unabhängiger Modrinth-basierter Minecraft Launcher für macOS.
Basis: https://github.com/modrinth/code, Tag v0.25.1
Fixierter Commit: 40db6f53103793ff08b8b725e09094a7091bba91
Modrinth-Lizenzen und Urheberhinweise bleiben erhalten. Dies ist ein
inoffizieller Entwicklungsstand, nicht die offizielle Modrinth App.

Was bereits implementiert ist
- App-Name Macrinth, neue Bundle-ID MacrinthApp, Original-App bleibt erhalten.
- Eigenes App-Symbol, eigener Name und eigenes Shortcut-Protokoll.
- BLUE: Original-Modrinth-Layout, Navigation, Bibliothek und Einstellungen.
  Blaue Markenfarben in Dunkel-, Hell-, OLED- und Retro-Modus; blaue
  Fortschrittsanzeigen, Auswahl, Fokus und Startbildschirm. Grün bleibt
  für tatsächliche Statusmeldungen (z. B. OK/Online), Rot für Fehler.
- Automatische Vulkan-Legacy-Integration direkt im Rust-Launch-Code.
- Nur auf Intel-macOS mit erkanntem Haswell-Accelerator (AppleIntelHD5000Graphics)
  und Intel-Java, für Minecraft Releases 26.2, 26.3, 26.4 und deren Punktupdates.
  26.4 wurde bereits mit der Bibliothek auf Finn-Lucas PC spielbar getestet;
  die Launcher-Automatik selbst wurde dort noch nicht getestet.
- Kopiert die gepinnte MoltenVK-Legacy-Bibliothek automatisch einmalig in den
  normalen Launcher-Bibliothekscache. Prüft genau die enthaltenen Bytes.
  Kein sudo, kein Root-Patch, keine Änderung an macOS, Kexts oder EFI.
- Fügt ein JVM-Argument zum Laden der Bibliothek und die Minecraft-Spieloption
  --graphicsBackend vulkan für diesen Start hinzu. Bestehende JVM-Argumente,
  explizite Vulkan-Bibliotheks- und Backend-Overrides bleiben erhalten.
  options.txt wird nicht verändert.
- Pro Instanz deaktivierbar: in Java-Argumenten -Dmacrinth.vulkanLegacy=false.
  Bei älteren/anderen Versionen oder anderer GPU gibt es keine Auto-Injektion.
  Keine automatische Software-Renderer-Aktivierung und kein Fake-FPS-Boost.
- Modpacks und Downloads verbleiben bei der bestehenden Modrinth-Engine.
  Minecraft-Anmeldung basiert auf unverändertem Microsoft-Login-Code.
  Ein eigener Datenordner schützt bestehende Modrinth-Profile. Der Modrinth-
  Account-Login nutzt weiterhin Upstream-Dienste; die lokale Callback-Methode
  bleibt erhalten, die externe Deep-Link-Fallback-Weiterleitung ist noch nicht
  getestet. Ein öffentliches Release erfordert separate Prüfung.

Vulkan Legacy
Quelle: https://github.com/kuymcc/MoltenVK/releases/tag/v1.4.2-rc1-oclp1
Unveränderte experimentelle Drittanbieter-Dylib, Lizenz Apache 2.0.
SHA256: a8f31d3a52ce1225a543caa72758ba0d938aee6a3cf675dc0b659fd379b34336
Quellcode: https://github.com/kuymcc/MoltenVK/tree/v1.4.2-rc1-oclp1
Für diese ältere GPU ist Vulkan-Funktionalität nicht in jeder beliebigen
Anwendung garantiert. Die Runtime-Probes sind kein neuer Kernel-GPU-Treiber.

Was noch NICHT fertig ist
Kein fertig gebautes .app oder DMG in diesem Archiv. Der Cloud-Computer
läuft unter Linux; vollständiges Tauri/macOS-Build, Microsoft-Anmeldung,
echte Modpack-Installation und kompletter Launch auf diesem Mac fehlen.
Kein automatisches Update vom offiziellen Modrinth-Updater aktiviert.
Ein öffentlicher produktiver Launcher braucht zusätzliche UI-, Update-,
Auth- und Sicherheitstests sowie gegebenenfalls eigene App-Registrierung.

Quellcode auf Intel-Mac vorbereiten und bauen
1. ZIP entpacken; Sequoia-Umzug zuerst fertigstellen.
2. Vorbereiten-Quellcode.command öffnen. Es lädt den exakt gepinnten
   offiziellen Quellcode, prüft Commit und Patch, legt unter ~/Macrinth-source-0.1-Blue
   einen neuen Ordner an und kopiert die gepinnte Runtime hinein.
   Ein vorhandenes Verzeichnis wird nicht überschrieben.
3. Build-Voraussetzungen installieren: Xcode, JDK 17, Node >=24.15, pnpm
   12.11.2, Rust 1.95 via rustup (offizielle Quellen).
4. Build-Mac.command öffnen. Es baut den Intel-Mac-Entwicklerbuild unter
   target/x86_64-apple-darwin/release-with-thin-lto/bundle/macos/Macrinth.app.
   Auf der alten CPU/HDD kann ein kompletter Rust+Gradle+Frontend-Build lange
   dauern und viel Platz brauchen. Für eine Veröffentlichung sollte ein
   separater macOS-CI-Build genutzt werden.
5. Macrinth neben Modrinth testen, ohne die originalen Profile zu verändern.
   Microsoft-Login und neues 26.4-Testprofil: zuerst Vanilla, dann Fabric/Sodium.
   Im Log erwarten wir "Macrinth: Vulkan Legacy enabled" und Vulkan im Spiel.
   Bei Problemen opt-out setzen, Logs sichern. Kein Systempatch erforderlich.

Tests (siehe TESTS.txt)
- Sieben Unit-Tests mit Rust 1.95 bestanden: Release-Erkennung, Hardware- und
  Architekturgating, Opt-out, explizite Overrides, Vulkan-Auswahl, Runtime-
  Cache und Manipulation/Symlink-Abweisung, No-op auf anderer Plattform.
- Intel-macOS-Ziel: Rust-Modul als Metadaten erfolgreich kompiliert.
- Patch auf sauberen Upstream-Quelldateien angewendet und Inhalt verglichen.
- Kein vollständiger App-Link, kein echter Launcher-End-to-End-Test.

GitHub Actions (optional, nur nach Zustimmung)
- Dieses Verzeichnis als Inhalt eines PRIVATEN GitHub-Repository bereitstellen.
- Die Workflow-Datei startet nicht automatisch. Vor manuellem Start das
  verbleibende inkludierte GitHub-Actions-Budget prüfen. Keine Mehrkosten
  ohne Zustimmung. Der Job ist auf 90 Minuten begrenzt.
- Actions > Macrinth Intel macOS test build > Run workflow.
- Intel-Mac-Runner macos-15-intel; verifiziert zum 28.12.2026:
  https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Nach erfolgreichem Build: Artifact Macrinth-0.1-Blue-Intel, enthält
  die Mac-App-ZIP mit SHA256 und Lizenzhinweisen. Keine signierte/notarisierte
  Release-App. Starttest mit neuem Profil und eigenem Minecraft-Konto.
- Der Workflow wurde vorbereitet, jedoch noch nicht auf macOS ausgeführt.
