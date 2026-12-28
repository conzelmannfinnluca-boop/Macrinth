MACRINTH 0.3 NAVY – INTEL-MAC ENTWICKLUNGSBUILD
==============================================
Inoffizieller, Modrinth-basierter Minecraft Launcher für Intel macOS.
Upstream: https://github.com/modrinth/code, Tag v0.25.1
Fixierter Commit: 40db6f53103793ff08b8b725e09094a7091bba91
Modrinth-Lizenzen und Urheberhinweise bleiben erhalten. Nicht offiziell
mit Modrinth, Mojang oder Apple verbunden.

WAS NEU IST – 0.3 NAVY
- Richtige dunkelblaue Oberflächen, Karten und Sidebar nach der Designvorlage.
- Eigene Macrinth-Wortmarke und M-Symbol auch im Titelbalken sowie auf Home.
- Beschriftete, responsive Navigation mit direkten echten Mod-, Modpack-,
  Ressourcenpaket- und Shader-Routen. Der obere Bereich bietet bei breiten
  Fenstern Navigations-Tabs und funktionierende Inhaltssuche.
- Welcome-Banner mit den tatsächlichen Funktionen Instanz erstellen und
  importieren; existierende Bibliothek und bestehende Konten behalten.
- Rechte Spalte: echte Vulkan-Legacy-Karte mit globaler Einstellung,
  Zustandsanzeige und Link in Java & Speicher. Individuelle Modpack-
  Einstellungen haben weiterhin Vorrang.
- Die Designvorlage ist ein Mockup. Hier sind echte Launcher-Komponenten
  angepasst, aber keine erfolgreiche native Mac-Ausführung nachgewiesen.

WEITERE FUNKTIONEN
- Vollständige Modrinth-Frontend-Struktur mit blauen Markenfarben.
- Vulkan Legacy als eigener Schalter in Java & Speicher: global sowie
  in den benutzerdefinierten Java-Einstellungen eines Modpacks.
- Der Schalter zeigt die gewählte Konfiguration; er behauptet nicht,
  die GPU vor dem eigentlichen Start geprüft zu haben.
- Automatischer Vulkan-Legacy-Start nur auf Intel-macOS, für erkanntes
  Haswell-Grafik-Backend und x86_64-Java sowie Minecraft 26.2–26.4
  (einschließlich Punktversionen). 26.4 wurde mit dem separaten
  Vulkan-Legacy-Paket auf der HD 4600 tatsächlich getestet.
- Eigene App- und Datenordnerkennung; bestehender Modrinth Launcher
  und dessen Konten, Welten und Einstellungen bleiben unverändert.
- Basisfunktionen (Konten, Modpacks, Downloads, Java, Instanzen) stammen
  weiterhin aus dem echten Modrinth-Quellcode. Kein nachgebautes Dummy-UI.
- Renderer- und Java-Argumente werden für den jeweiligen Spielstart
  angepasst. Eigene Bibliotheks- und Backend-Overrides bleiben erhalten.
  Kein Root-Patch, keine Systemdatei-, EFI- oder options.txt-Änderung.
- Ungeprüfte Versionsreihen sowie andere Plattformen bleiben unverändert.
- Das ist keine neue GPU-Hardware und keine garantierte FPS-Steigerung.

LOKAL AUF DEINEM INTEL-MAC BAUEN
1. Erst den macOS-Umzug abschließen. ZIP entpacken.
2. Macrinth-Bauen.command öffnen und JA eingeben.
   Kein Homebrew erforderlich. Apples Command Line Tools werden bei Bedarf
   über den Apple-Installationsdialog angeboten; danach den Assistenten
   erneut öffnen.
3. Der Assistent lädt gepinnte, SHA-256-geprüfte Node-, pnpm-, Rust- und
   Java-Buildwerkzeuge in einen eigenen Benutzerordner. Es werden mindestens
   30 GB freier Speicher benötigt, mehrere GB Abhängigkeiten heruntergeladen
   und ein vollständiger Tauri-Intel-Build gestartet.
4. Bei einem tatsächlich erfolgreichen Build wird die Mach-O-Architektur
   geprüft und Macrinth.app (wenn noch nicht vorhanden) in ~/Applications
   angelegt. Bestehende Apps werden nicht überschrieben. Bei einem Fehler
   bleibt der Fehler im Build-Protokoll; ein erneuter Start kann die bereits
   geprüften Downloads verwenden.
5. Die App ist ein nicht notarisierter Entwicklungsbuild. Prüfe nur diesen
   selbst gebauten App-Bundle, keine macOS-Schutzfunktionen global abschalten.

ALTERNATIVE: BUILD AUF EINEM MACOS-RECHNER
Vorbereiten-Quellcode.command und Build-Mac.command einzeln verwenden,
wenn Apple Command Line Tools oder Xcode sowie Node >=24.15, pnpm 12.11.2,
Rust 1.95.0, JDK 17 und genügend Speicher vorhanden sind.
Der bereitgelegte GitHub Actions Workflow ist ausschließlich manuell
startbar. Private macOS-Runner können Kosten verursachen; erst nach
Bestätigung von Berechtigung und Budget starten. Keine automatische
Veröffentlichung, keine versteckten Gebühren.

VULKAN LEGACY
Quelle: https://github.com/kuymcc/MoltenVK/releases/tag/v1.4.2-rc1-oclp1
Unveränderte experimentelle Drittanbieter-Dylib, Lizenz Apache 2.0.
SHA256: a8f31d3a52ce1225a543caa72758ba0d938aee6a3cf675dc0b659fd379b34336
Quellcode: https://github.com/kuymcc/MoltenVK/tree/v1.4.2-rc1-oclp1
Der Runtime-Cache gehört Macrinth. Vorhandene explizite Einstellungen
haben Vorrang. Alternativ deaktivieren mit -Dmacrinth.vulkanLegacy=false.
Bei Abstürzen zuerst nur eine neue Testinstanz/Testwelt verwenden.

TESTSTATUS UND GRENZEN
Im Archiv ist KEINE kompilierte Macrinth.app und kein DMG.
Der Linux-Frontend-Produktionsbuild, der Quellcode-Patch und zehn
automatisierte Policy-Tests wurden erfolgreich ausgeführt.
Die Intel-macOS-Rust-Modulprüfung ist keine vollständige native App.
Der vollständige Tauri-Build, Java-Agent-Build auf diesem Cloud-Rechner
(Netzwerkblockade beim Gradle-Download), Microsoft-/Modrinth-Anmeldung,
echter Modpack-Download, Launcher-Start auf Finn-Lucas PC und Notarisierung
sind noch nicht bestätigt. Kein Versprechen eines öffentlichen Releases.
Eigene App-/Dienstregistrierung, Lizenzprüfung und Live-Tests sind vor
einer Veröffentlichung erforderlich. Die integrierte offizielle
Update-Funktion wird nicht aktiviert.

SICHERER ERSTER TEST NACH DEM BUILD
1. Macrinth separat starten. Bestehendes Modrinth unverändert lassen.
2. Microsoft-Konto auf dem offiziellen Anmeldedialog anmelden und
   eine neue Vanilla-Instanz Minecraft 26.4 erstellen.
3. Vulkan Legacy automatisch aktiviert lassen. Eine neue Welt öffnen,
   F3 prüfen: Vulkan/MoltenVK und keine Grafikfehler.
4. Zweites Fabric-Testprofil anlegen, Mods einzeln hinzufügen.
   Erst nach erfolgreichem Test eigene Instanzen/Welten importieren.
5. Bei Fehlern den Launcher-Log und Spiel-Log sichern; niemals Passwörter
   oder Account-Token weitergeben.
