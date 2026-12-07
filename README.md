# INTERLIS Web-Check-Service (ILICOP) <!-- omit in toc -->

[![CI](https://github.com/geowerkstatt/interlis-check-service-gwp/actions/workflows/ci.yml/badge.svg)](https://github.com/geowerkstatt/interlis-check-service-gwp/actions/workflows/ci.yml)
[![Release](https://github.com/geowerkstatt/interlis-check-service-gwp/actions/workflows/release.yml/badge.svg)](https://github.com/geowerkstatt/interlis-check-service-gwp/actions/workflows/release.yml)

Webbasierter Checkservice für INTERLIS Datenabgaben

![INTERLIS Web-Check-Service](./assets/ilicheck_app_screenshot.png)

## Inhaltsverzeichnis <!-- omit in toc -->

- [Quick Start](#quick-start)
- [GWP Konfiguration](#gwp-konfiguration)
- [Individuelle Anpassung](#individuelle-anpassung)
  - [ilivalidator](#ilivalidator)
  - [Web-Check-Service](#web-check-service)
- [REST API](#rest-api)
- [Konfiguration von Prüfprofilen](#konfiguration-von-prüfprofilen)
  - [ilidata.xml Konfiguration](#ilidataxml-konfiguration)
    - [Default-Profil](#default-profil)
    - [Spezifisches erweitertes Profil](#spezifisches-erweitertes-profil)
- [QGIS-Projekt Konfiguration](#qgis-projekt-konfiguration)
- [ili2db Schemaimport](#ili2db-schemaimport)
- [Health Check API](#health-check-api)
- [Einrichten der Entwicklungsumgebung](#einrichten-der-entwicklungsumgebung)
- [Neue Version erstellen](#neue-version-erstellen)
- [Fork aktualisieren](#fork-aktualisieren)
- [Lizenz](#lizenz)

## Quick Start

Mit [Docker](https://www.docker.com/) kann der *INTERLIS Web-Check-Service* in einer isolierten Umgebung mit Docker Containern betrieben werden. Eine Beispiel-Konfiguration (`docker-compose.yml`) befindet sich im nächsten Abschnitt. 
Für die Authentifizierung gegenüber des NuGet Repositories von [GeoW.Interlis.Tools](https://github.com/geowerkstatt/GeoW.Interlis.Tools) müssen für Docker-Compose die folgende zwei TXT-Dateien im gleichen Verzeichnis wie das `docker-compose.yml` erstellt werden:
- `github_nuget_user.txt`: GitHub Benutzername als einziger Inhalt
- `github_nuget_token.txt`: [PAT](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#creating-a-personal-access-token-classic) mit mindestens `read:packages` Berechtigung als einziger Inhalt

Danach kann die Umgebung mit `docker compose up` hochgefahren werden.

Um einen ersten Augenschein der Applikation zu nehmen, kann der Container in der Kommandozeile wie folgt gestartet werden:

```bash
docker run -it --rm -p 8080:8080 ghcr.io/geowerkstatt/interlis-check-service-gwp:latest
```

`docker-compose.yml`

```yaml
version: '3'
services:
  web:
    # Docker image (NAME:TAG)
    #   - image: ghcr.io/geowerkstatt/interlis-check-service-gwp:v3
    #     Stable tag for a specific major version
    #
    #   - image: ghcr.io/geowerkstatt/interlis-check-service-gwp:v3.2.1
    #     Stable tag for a specific version
    #
    #   - image: ghcr.io/geowerkstatt/interlis-check-service-gwp:latest
    #     Points to the latest stable tag, no matter what the current major version is
    #     May contain breaking changes and incompatibilities
    #     NOT RECOMMENDED!
    #
    #   - image: ghcr.io/geowerkstatt/interlis-check-service-gwp:edge
    #     Reflects the last commit on the default branch (main)
    #     May contain breaking changes and incompatibilities
    #     NOT RECOMMENDED!
    image: ghcr.io/geowerkstatt/interlis-check-service-gwp:v3
    # Docker container restart behavior
    restart: unless-stopped
    # Mount paths as volumes
    #
    # volumes:
    #   - /path/to/logs:/logs
    #     Application and error logs
    #
    #   - /path/to/uploads:/uploads
    #     Transfer files, ilivalidator and session logs
    #
    #   - /path/to/plugins:/plugins
    #     Folder containing optional ilivalidator plugins (jar files)
    #
    #   - /path/to/web-assets:/web-assets
    #     Folder containing optional custom web assets
    #     examples: - favicon.ico
    #               - app.png (max-height: 200px, max-width: 650px)
    #               - vendor.png (max-height: 70px, max-width: 200px)
    #               - impressum.md (imprint as Markdown-formatted document)
    #               - datenschutz.md (privacy statement as Markdown-formatted document)
    #               - info-hilfe.md (operating instructions as Markdown-formatted document)
    #               - banner.md (info banner appearing on first validation, as Markdown-formatted document)
    #               - nutzungsbestimmungen.md (terms of use as Markdown-formatted document)
    #                 Adding this document means the user must agree to the terms prior validation
    #               - quickstart.txt (line-separated brief instructions as plain text document)
    volumes:
      - ./logs:/logs
      - ./uploads:/uploads
      - ./plugins:/plugins
      - ./web-assets:/web-assets
      - ./repository:/repository
    # Add environment variables
    #
    # environment:
    #   - PUID=1000
    #     Optional, Default user id 1654
    #     Using PUID and PGID allows to map the container's internal user to a user on the
    #     host machine which prevents permisson issues when writing files to the mounted volume
    #
    #   - PGID=1000
    #     Optional, Default group id 1654
    #     Using PUID and PGID allows to map the container's internal user to a user on the
    #     host machine which prevents permisson issues when writing files to the mounted volume
    #
    #   - DELETE_TRANSFER_FILES=true
    #     Optional, If set to true, transfer files get deleted right after ilivalidator
    #     has completed validation
    #     Default false
    #
    #   - TRANSFER_AND_LOG_DATA_RETENTION=15 minutes
    #     Optional, If set, transfer files and ilivalidator log files older than the
    #     specified value get deleted
    #     Keep in mind, a validation may last for several minutes. In order to prevent files
    #     from getting deleted during a long running validation choose at least '15 minutes'
    #     Default unset (preserves logs and transfer files forever)
    #     examples: - 30 minutes
    #               - 10 hours
    #               - 5 days
    #               - 3 weeks
    #               - 6 months
    #               - 1 year
    #
    #   - ILIVALIDATOR_VERSION=1.11.10
    #     Optional, Default latest version available from https://interlis.ch/downloads/ilivalidator
    #
    #   - ILIVALIDATOR_ENABLE_TRACE=true
    #     Optional, Enable validation trace messages, Default false
    #
    #   - ENABLE_GPKG_VALIDATION=true
    #     Optional, Default false
    #
    #   - ILITOOLS_CACHE_DIR=/custom-cache
    #     Optional directory path to override where ilitools should save their cache, Default /cache
    #
    #   - /path/to/local/model/repository:/repository
    #     Folder containing the local model repository
    #
    #   - ILI2GPKG_VERSION=4.7.0
    #     Optional, Default latest version available from https://interlis.ch/downloads/ili2db
    #     The ili2gpkg version is only taken into account if ENABLE_GPKG_VALIDATION is set to true
    #
    #   - PROXY=http://USER:PASSWORD@example.com:8080
    #     Optional, Configuring proxy settings for all apps in the container
    #     Protocol (e.g. http://) and port (e.g. 8080) is mandatory in order do be able
    #     to parse values for ilivalidator properly
    #     examples: - http://example.com:8080
    #               - https://host.example.com:443
    #               - http://10.10.5.68:5698
    #               - https://USER:PASSWORD@10.10.5.68:8443
    #
    #   - NO_PROXY=host.example.com,10.1.0.0/16
    #     Optional, Specifies URLs that should be excluded from proxying
    #
    #   - CUSTOM_APP_NAME=ilicop
    #     Optional custom application name
    #     Default INTERLIS Web-Check-Service
    #
    #   - CUSTOM_VENDOR_LINK=https://www.example.com
    #     Optional link to the vendors webpage
    #     The link is only taken into account if there is a corresponding vendor.png
    environment:
      - PUID=1000
      - PGID=1000
    # Expose ports (HOST:CONTAINER)
    #
    # ports:
    #   - 3080:8080
    #     Map port 8080 in the container to any desired port on the Docker host
    #     INTERLIS Web-Check-Service web app runs on port 8080 inside the container
    ports:
      - 3080:8080
```

## GWP Konfiguration

Um den INTERLIS Web-Check-Service für GWP zu konfigurieren muss ein Config-Ordner mit folgender Struktur erstellt werden:
<pre>
{ConfigDir}
├───example_profile1
|   ├───{DataGpkgFileName}
|   ├───{QgisProjectFileName}
|   ├───{PostSqlScriptFileName}
│   └───{AdditionalFilesFolderName}
│       └───...
├───example_profile2
│   └───...
</pre>

- `{ConfigDir}`:<br>Ordner für die GWP Konfiguration. Enthält für jedes Profil einen eigenen Unterordner.
- `{DataGpkgFileName}`:<br>Template GeoPackage Datei für das jeweilige Profil. Es muss das Schema für die benötigten INTERLIS Modelle enthalten.
- `{QgisProjectFileName}`:<br>Optionales QGIS Projekt für das jeweilige Profil. Wird im QGIS Server für die Visualisierung der Ergebnisse verwendet. Im Web wird nur das erste Layer angezeigt. Dieses Layer kann aber ein Parent-Layer mit Child-Layers sein.
- `{PostSqlScriptFileName}`:<br>Optionales SQL Script für das jeweilige Profil. Es wird mit dem Import der Logs von ili2gpkg mittels `--postScript` ausgeführt.
- `{AdditionalFilesFolderName}`:<br>Optionaler Ordner für zusätzliche Dateien, die für das jeweilige Profil im ZIP ausgeliefert werden sollen.

Die Pfade, Namen und Weiteres können im `appsettings.json` konfiguriert werden:
```javascript
"GwpProcessor": {
    "ConfigDir": "" // optional
    "DataGpkgFileName": "", // default: "data.gpkg"
    "QgisProjectFileName": "", // default: "service.qgs"
    "PostSqlScriptFileName": "", // default: "postscript.sql"
    "AdditionalFilesFolderName": "" // default: "AdditionalFiles"
    "ZipOutputFileName": "" // default: "gwp_results_log.zip". Interner Name der ZIP Datei, welche für jeden Job erstellt wird.
    "ErrorStatisticCsvFileName": "" // default: "error_stat.csv". Name mit welchem die generierte CSV Datei mit der Fehler-Statistik dem ZIP hinzugefügt wird.
}
```

## Individuelle Anpassung

Der INTERLIS Web-Check-Service kann in folgenden Bereichen individuell an eigene Bedürfnisse angepasst werden. Dies erfolgt entweder über das Setzen von Umgebungsvariablen oder über zusätzliche Dateien beim Starten des Docker-Containers. Eine ausführliche Beschreibung befindet sich in der oben aufgeführten [docker-compose.yml](#docker-composeyml) Beispielkonfiguration.

### ilivalidator

- Einzelne Prüfungen ein oder ausschalten
- Eigene Fehlermeldungen inkl. Attributwerte definieren
- Prüfung gegen weitere INTERLIS-Modelle
- Konfiguration der verwendeten ilivalidator Version
- Unterstützung von ilivalidator Plugins
- Unterstützung von zusätzlichen INTERLIS-Modellen (serverseitig)
- Unterstützung von zusätzlichen Katalogdateien (serverseitig)

### Web-Check-Service

- Konfiguration der Aufbewahrungszeit der Transferdateien und ilivalidator Log-Dateien auf dem Server
- Eigenes Favicon-Icon
- Eigenes Anbieter-Logo mit Verlinkung zu eigener Webseite
- Eigenes Applikations-Logo
- Eigener Applikationsname
- Einbinden eines Impressums
- Einbinden von Datenschutzbestimmungen
- Einbinden eines Banners
- Einbinden von Nutzungsbestimmungen, die vor der Prüfung vom Benutzer akzeptiert werden müssen
- Einbinden eines Benutzerhandbuchs
- Einbinden eines Quick-Start-Guides

![Beispiel eines individuell angepassten INTERLIS Web-Check-Service](./assets/ilicheck_app_screenshot_customized.png)

## REST API

Der INTERLIS Web-Check-Service ist seit Version 3 vollständig über eine REST API steuerbar. Damit lassen sich Validierungen von INTERLIS Transferdateien in beliebige bestehende Datenfreigabe-Prozesse integrieren. Eine komplette Schnittstellenbeschreibung inkl. Code-Beispielen für verschiedene Client-Technolgien, sowie der Möglichkeit die REST Schnittstelle direkt im Browser zu testen steht unter `https://<host>:<port>/api` oder unter  [ilicop.ch/api](https://ilicop.ch/api) zur Verfügung.

![REST API Schnittstellenbeschreibung](./assets/ilicheck_rest_api.png)

## Konfiguration von Prüfprofilen

Seit der Version 5 unterstützt der INTERLIS Web-Check-Service sogenannte Prüfprofile. Prüfprofile ermöglichen, dass ein Transferfile gegenüber einem spezifischen Set von Regeln geprüft wird:
![Profilauswahl](./assets/ilicheck_app_screenshot_profile.png)

Die eigentliche Validierung wird nativ mittels INTERLIS beschrieben. Dazu können bestehende Modelldefinitionen ergänzt oder mittels sogenannter Validierungsmodelle erweitert werden. 
Folgende Dokumentationen beschreiben diese Möglichkeit für die Nutzung mit ilivalidator:

[Workshop 'Datenqualität und INTERLIS: ilivalidator nutzen und verstehen'](https://github.com/moflexch/awt3_validierung/tree/main/ws1)
[Workshop 'Fortgeschrittene Datenvalidierung mittels ilivalidator und Validierungsmodellen/Konsistenzbedingungen'](https://github.com/moflexch/awt3_validierung/tree/main/ws2)

Die so erstellten Konfigurationen stellen die Basis für die Integration im INTERLIS Web-Check-Service dar.

### ilidata.xml Konfiguration

Die Datei ilidata.xml stellt den Einstiegspunkt für die Interpretation der zur Verfügung stehenden Profile dar. Dabei wird jedes Profil mittels einem Dataset vom Typ `http://codes.interlis.ch/type/metaconfig` konfiguriert. In der Folge wird die Konfiguration von zwei Profilen beschrieben:

#### Default-Profil

Der Profilsupport setzt voraus, dass eine profillose, modellunabhängige Validierung ("DEFAULT") deklariert wird, welche auf eine Datei default.ini zeigt:

```xml
<DatasetIdx16.DataIndex.DatasetMetadata TID="1">
        <id>DEFAULT</id>
        <title>
          <DatasetIdx16.MultilingualText>
            <LocalisedText>
              <DatasetIdx16.LocalisedText>
                <Text></Text>                <!--Do not give default Profile a display name-->
              </DatasetIdx16.LocalisedText>
            </LocalisedText>
          </DatasetIdx16.MultilingualText>
        </title>
        <categories>
          <DatasetIdx16.Code_>
            <value>http://codes.interlis.ch/type/metaconfig</value>
          </DatasetIdx16.Code_>
        </categories>
        <files>
          <DatasetIdx16.DataFile>
            <fileFormat>text/plain</fileFormat>
            <file>
              <DatasetIdx16.File>
                <path>default.ini</path>
              </DatasetIdx16.File>
            </file>
          </DatasetIdx16.DataFile>
        </files>
      </DatasetIdx16.DataIndex.DatasetMetadata>
```

Die referenzierte `default.ini`-Datei kann grundsätzliche Konfigurationen für Validierungen ohne konkretes Profil enthalten:

```ini
[ch.ehi.ilivalidator]
allObjectsAccessible="true"
```

#### Spezifisches erweitertes Profil

Die folgende Profildeklaration zeigt ein Beispiel, welches auf eine konkrete meta-Konfiguration zeigt und eine mehrsprachige Profilbeschreibung bietet:

```xml
      <DatasetIdx16.DataIndex.DatasetMetadata TID="2">
        <id>DMAV_V1_0_Validierung-meta</id>
        <version>current</version>
        <owner>mailto:dmav@geow.ch</owner>
        <title>
          <DatasetIdx16.MultilingualText>
            <LocalisedText>
              <DatasetIdx16.LocalisedText>
                <Language>de</Language>
                <Text>DMAV mit Zusatzanforderungen</Text>
              </DatasetIdx16.LocalisedText>
              <DatasetIdx16.LocalisedText>
                <Language>fr</Language>
                <Text>DMAV avec des règles supplémentaires</Text>
              </DatasetIdx16.LocalisedText>
            </LocalisedText>
          </DatasetIdx16.MultilingualText>
        </title>
        <categories>
          <DatasetIdx16.Code_>
            <value>http://codes.interlis.ch/type/metaconfig</value>
          </DatasetIdx16.Code_>
        </categories>
        <files>
          <DatasetIdx16.DataFile>
            <fileFormat>text/plain</fileFormat>
            <file>
              <DatasetIdx16.File>
                <path>DMAV_V1_0_Validierung-meta.ini</path>
              </DatasetIdx16.File>
            </file>
          </DatasetIdx16.DataFile>
        </files>
      </DatasetIdx16.DataIndex.DatasetMetadata>
    </DatasetIdx16.DataIndex>
```

Die hier referenzierte Meta-Konfiguration enthält einerseits eine Auflistung der akzeptierten Modelle (`models=`) sowie die Referenz auf eine ilidata-Konfiguration mittels der Angabe der Id aus dem ilidata.xml-File (`config=ilidata:<Id>`):

```ini
[ch.ehi.ilivalidator]
models="DMAV_Bodenbedeckung_V1_0;DMAV_DauerndeBodenverschiebungen_V1_0;DMAV_Dienstbarkeitsgrenzen_V1_0;DMAV_Einzelobjekte_V1_0;DMAV_FixpunkteAVKategorie2_V1_0;DMAV_FixpunkteAVKategorie3_V1_0;DMAV_FixpunkteLV_V1_0;DMAV_Gebaeudeadressen_V1_0;DMAV_Grundstuecke_V1_0;DMAV_HoheitsgrenzenAV_V1_0;DMAV_HoheitsgrenzenLV_V1_0;DMAV_Nomenklatur_V1_0;DMAV_PLZ_Ortschaft_V1_0;DMAV_Rohrleitungen_V1_0;DMAV_Toleranzstufen_V1_0;DMAVSUP_UntereinheitGrundbuch_V1_0"
config=ilidata:DMAV_V1_0_Validierung
```

Eine vollständige Dokumentation der metaconfig-Optionen ist unter folgendem Link zu finden: https://github.com/claeis/ilivalidator/blob/master/docs/ilivalidator.rst#meta-konfiguration

Die über `config=` referenzierte Konfiguration liegt mit der entsprechenden Id als DatasetMetadata-Objekt in der ilidata.xml-Datei vor. Im Gegensatz zu den beiden Profilkonfigurationen ist diese vom Typ `http://codes.interlis.ch/type/ilivalidatorconfig` und wird darum nicht als Profil interpretiert:


```xml
      <DatasetIdx16.DataIndex.DatasetMetadata TID="3">
        <id>DMAV_V1_0_Validierung</id>
        <categories>
          <DatasetIdx16.Code_>
            <value>http://codes.interlis.ch/type/ilivalidatorconfig</value>
          </DatasetIdx16.Code_>
        </categories>
        <files>
          <DatasetIdx16.DataFile>
            <fileFormat>text/plain</fileFormat>
            <file>
              <DatasetIdx16.File>
                <path>DMAV_V1_0_Validierung.ini</path>
              </DatasetIdx16.File>
            </file>
          </DatasetIdx16.DataFile>
        </files>
      </DatasetIdx16.DataIndex.DatasetMetadata>
```

Die hier referenzierte ini-Datei deklariert beispielsweise das oder die zu verwendenden `additionalModels` sowie weitere spezifische Validierungs-Einstellungen (wie zB. spezifische und mehrsprachige Logmeldungen):

```ini
["PARAMETER"]
additionalModels="DMAV_V1_0_Validierung"

["DMAV_Bodenbedeckung_V1_0.Bodenbedeckung.BBNachfuehrung.CH080101"]
msg_de="Benutzerschlüssel ist nicht eindeutig (Attributkombination: NBIdent, Identifikator)"
msg="Benutzerschlüssel ist nicht eindeutig (Attributkombination: NBIdent, Identifikator)"
msg_fr="La clé utilisateur n'est pas unique (Combinaison d'attributs : IdentDN, Identification)"
...
```

## QGIS-Projekt Konfiguration

Das QGIS-Projekt, welches für den Kartendienst verwendet wird, muss die folgenden zu prüfenden Eigenschaften umfassen:

* Layernamen dürfen keine Leer- oder Sonderzeichen enthalten
* Legende muss einen (1) top-Layer enthalten, da das Laden der Legende über einen Layer 0 erfolgt.
* Das Projekt muss vor der Publizierung auf QGIS Server Konformität geprüft werden: Project > Eigenschaften > QGIS Server > Testkonfiguration > Starten... (Erwartung: "Projekt ist gültig")
* Räumliche Ausdehnung des Dienstes prüfen!

## ili2db Schemaimport

Die data.gpkg Datei wird mittels folgender Parametrisierung aufgebaut:

```
java -jar ili2gpkg-5.3.1.jar --schemaimport ^
  --dbfile data.gpkg ^
  --modeldir ".\data\repositories;https://models.interlis.ch" ^
  --models "GWP_Bern_13_1;GWP_Bern_13_2;GWP_Bern_13_3;IliVErrors" ^
  --defaultSrsCode 2056 ^
  --smart2Inheritance ^
  --coalesceCatalogueRef --coalesceMultiSurface --coalesceMultiLine ^
  --coalesceMultiPoint --coalesceArray --coalesceJson ^
  --expandMultilingual --expandLocalised ^
  --nameByTopic ^
  --createBasketCol --createTidCol ^
  --sqlEnableNull ^
  --createNlsTab
```

## Health Check API

Für das Monitoring im produktiven Betrieb steht unter `https://<host>:<port>/health` eine Health Check API zur Verfügung. Anhand der Antwort *Healthy* (HTTP Status Code 200), resp. *Unhealthy* (HTTP Status Code 503) kann der Status der Applikation bspw. mit cURL abgefragt werden.

```bash
curl -f https://<host>:<port>/health || exit 1;
```

Der Health Check ist auch im Docker Container integriert und kann ebenfalls über eine Shell abgefragt werden.

```bash
docker inspect --format='{{json .State.Health.Status}}' container_name
```

## Einrichten der Entwicklungsumgebung

Folgenden Komponenten müssen auf dem Entwicklungsrechner installiert sein:

- Git
- Visual Studio 2026 oder Visual Studio Code
- Node.js 20 LTS

1. Git Repository klonen:  
   Öffne Git Shell und navigiere in den lokalen Projekt Root  
   `git clone https://github.com/geowerkstatt/interlis-check-service-gwp.git`

1. Das NuGet Repository von GeoW.Interlis.Tools hinzufügen:  
   Dafür ein `nuget.config` erstellen, wie es in der [README der GeoW.Interlis.Tools](https://github.com/geowerkstatt/GeoW.Interlis.Tools?tab=readme-ov-file#github-nuget-feed) beschrieben ist. 

1. Web-App (React Client und .NET Core Backend) starten:  
   `IIS Express` Launch-Profil im Visual Studio resp. Visual Studio Code mit F5 starten  

1. Vite Development Server für den React Client starten:  
   Öffne eine weitere Shell im Ordner `./src/Ilicop.Web/ClientApp` und führe aus:  
   `npm install` (nur beim ersten Mal)  
   `npm run dev` Um den Vite Development Server zu starten

## Neue Version erstellen

Ein neuer GitHub *Pre-release* wird bei jeder Änderung auf [main](https://github.com/geowerkstatt/interlis-check-service-gwp) [automatisch](./.github/workflows/pre-release.yml) erstellt. In diesem Kontext wird auch ein neues Docker Image mit dem Tag *:edge* erstellt und in die [GitHub Container Registry (ghcr.io)](https://github.com/geowerkstatt/interlis-check-service-gwp/pkgs/container/interlis-check-service-gwp) gepusht. Der definitve Release erfolgt, indem die Checkbox *This is a pre-release* eines beliebigen Pre-releases entfernt wird. In der Folge wird das entsprechende Docker Image in der ghcr.io Registry mit den Tags (bspw.: *:v1*, *:v1.2.3* und *:latest*) [ergänzt](./.github/workflows/release.yml).

## Fork aktualisieren

Dieses Repository ist ein Fork vom Hauptrepository [Interlis-Check-Service](https://github.com/geowerkstatt/interlis-check-service).
Wenn Änderungen im Hauptrepository gemacht wurden, können sie diesen Fork übernommen werden. Dafür muss das Hauptrepository als weiteren `remote` hinzugefügt werden.
Danach kann der benötigte Branch vom Hauptrepository in einen beliebigen Branch vom Fork gemerged werden.

Z.B. kann `main` von diesem Fork wie folgt mit `main` vom Hauptrepository aktualisiert werden:
```bash
# Hinzufügen des Hauptrepositories als upstream
git remote add upstream https://github.com/geowerkstatt/interlis-check-service.git

git fetch upstream

git checkout -b my-merge-branch

git merge upstream/main
```
Folgend können die Änderungen wie gewohnt von `my-merge-branch` mittels PR in `main` gemerged werden.

## Lizenz

Dieses Projekt ist unter der [GNU Affero General Public License Version 3 (AGPLv3)](https://www.gnu.org/licenses/agpl-3.0.html) lizenziert. Eine Kopie der Lizenz ist [hier](./LICENSE) abgelegt.
