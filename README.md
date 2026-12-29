# Macrinth

Ein inoffizieller Modrinth-basierter Minecraft Launcher für Intel-macOS,
insbesondere ältere Macs bzw. Intel-Haswell-Systeme mit der passenden
Grafikbeschleunigung. Die Blue/Navy-Oberfläche kombiniert die bekannte
Modrinth-Struktur mit Macrinth-Branding und einer optionalen,
experimentellen Vulkan-Legacy-Kompatibilitätsbibliothek.

## Entwicklungsstände

| Version | Schwerpunkt | Status |
| --- | --- | --- |
| 0.1.0 Cobalt | Basis-Fork, automatische Vulkan-Legacy-Unterstützung, blaue Oberfläche | Intel-Build erfolgreich |
| 0.2.0 Sapphire | Vulkan-Schalter, lokaler Ein-Klick-Bauassistent, Intel-Build-Workflow | Intel-Build erfolgreich |
| 0.3.0 Navy | Navy-Design, beschriftete Navigation, Suche und Vulkan-Karte | Intel-Build erfolgreich |

**Native Intel-Mac-Entwicklerbuilds:** Cobalt, Sapphire und Navy wurden auf einem echten macOS-x86_64-Runner erfolgreich gebaut. ZIP-Prüfsummen, Bundle-Metadaten und Mach-O-Architektur wurden geprüft. Die Programme sind nicht notarisiert; der Spielstart auf echter Zielhardware ist noch zu testen. Die BuildKits enthalten die gepinnten Quellcode-Patches und Build-Skripte, keine Minecraft-Spieldateien.

Die fertigen Testbuilds sind vorläufig als [GitHub-Actions-Artefakte](https://github.com/conzelmannfinnluca-boop/Macrinth/actions/runs/52386697995) verfügbar (GitHub-Anmeldung erforderlich, befristet). Alle drei Builds sind erfolgreich abgeschlossen.

Die eigentliche Vulkan-Legacy-Bibliothek wurde separat auf Intel HD 4600 mit
Minecraft 26.4 getestet. Die automatische Launcher-Integration benötigt
noch einen Live-Test. Bei älteren oder nicht unterstützten Minecraft-
Versionen wird die Grafikbibliothek nicht automatisch aktiviert.

## Mac-Build

Für 0.3 Navy: ZIP entpacken und `Macrinth-Bauen.command` auf einem Intel-Mac
ausführen. Der Assistent lädt gepinnte Buildwerkzeuge, prüft die Hashes,
baut den echten Launcher und prüft die Architektur, bevor er ihn im
Benutzer-Programme-Ordner bereitstellt. Internet und mindestens 30 GB
freier Speicher erforderlich. Kein Homebrew nötig; Apple Command Line Tools
werden bei Bedarf durch Apple installiert. Bestehende Launcher bleiben unverändert.

Die [Intel-macOS-Builds](https://github.com/conzelmannfinnluca-boop/Macrinth/actions/workflows/intel-macos-release-builds.yml) laufen auf kostenlosen Standard-Runnern des öffentlichen Repositorys. Der Workflow wird manuell gestartet. Erfolgreich geprüfte Entwicklerbuilds werden unter [Releases](https://github.com/conzelmannfinnluca-boop/Macrinth/releases) bereitgestellt.

## Quellen und Lizenz

Basierend auf Modrinth v0.25.1 (Commit
40db6f53103793ff08b8b725e09094a7091bba91):
https://github.com/modrinth/code

Die App und das App-Frontend stehen unter GPL-3.0-only; die jeweiligen
Upstream-Lizenzhinweise gelten weiter. Vulkan Legacy verwendet unverändert
die experimentelle Apache-2.0-lizenzierte Bibliothek von
https://github.com/kuymcc/MoltenVK/releases/tag/v1.4.2-rc1-oclp1 .
Macrinth ist weder ein offizielles Modrinth- noch ein Mojang- oder Apple-Produkt.
