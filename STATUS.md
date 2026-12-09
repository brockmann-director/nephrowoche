# NephroWoche – Stand 09.12.2026

Wöchentlicher Nephrologie-Überblick für Jans Vater, einen Nephrologen mit eigenem Dialysezentrum. Der Schwerpunkt liegt auf Dialyse, vor allem Peritonealdialyse und Peritonitis. Weltweite Studien und Meldungen werden auf Deutsch zusammengefasst und nach Wichtigkeit sortiert. Einträge lassen sich merken und als gelesen markieren.

Das Brainstorm-Dokument mit den Entscheidungen von Anfang an liegt hier: https://claude.ai/artifact/3GM61E6umnWfnvfAqxY47b

## Läuft

- **Version 1.2** der App ist live auf GitHub Pages: https://brockmann-director.github.io/nephrowoche/
  - Der persönliche Link hat die Form `…/?k=<token>`.
  - Mit `?demo` öffnet sich eine Beispielausgabe.
- **Wochenlauf** (`.github/workflows/weekly.yml`): sonntags 01:00 UTC.
  - Der erste echte Lauf am 20.11. dauerte 7 Minuten und kostete etwa 0,78 $. Er brachte 15 ausführliche Einträge, 40 Listeneinträge und 2 Termine.
  - Die Läufe vom 22.11., 29.11. und 06.12. waren erfolgreich (Details im Laufprotokoll unten).
- **Keep-alive** (`.github/workflows/keepalive.yml`): zweimal täglich ein Schreibzugriff (`nw_ping`), siehe unten.
- **Montags-Mail** (`.github/workflows/mail.yml`): montags um 7 Uhr Berliner Zeit an den Vater.
  - Ein manueller Start mit `force` verschickt sofort.
  - Pro Ausgabe geht höchstens eine Mail raus (`stats.mailed_at`).
  - Die Test-Mail vom 20.11. ist angekommen.

## Aufbau

| Teil | Was |
|---|---|
| `index.html`, `config.js`, `demo.js`, `manifest.webmanifest`, Icons | Die App für Browser und iPhone-Homebildschirm (PWA). Am großen Bildschirm laufen Liste und Eintrag in zwei getrennt scrollenden Spalten. |
| `supabase/setup.sql` | Tabellen `nw_*` und RPCs, die den Token prüfen. RLS ist dicht, Lesen und Schreiben gehen nur über diese RPCs. `service_role` bekommt eigene Rechte, weil im Projekt die automatische Rechtevergabe aus ist. |
| `pipeline/sources.py`, `feeds.json` | Quellen: PubMed (7 Tage), Europe PMC Preprints, ClinicalTrials.gov und RSS-Feeds von Healio, KI, AJKD, PDI, NEJM, Lancet, JAMA, EMA (BMJ über PubMed) und Ärzteblatt. |
| `pipeline/llm.py` | Vorsortierung mit Haiku 5.5, Zusammenfassungen mit Opus 5.5 über die Batch-API und Terminsuche per Websuche. |
| `pipeline/weekly.py` | Ablauf: sammeln, Dubletten entfernen, vorsortieren, nach dem Interessenprofil gewichten (Gemerktes und Gelesenes zählen), Top 10–15 auswählen, zusammenfassen und in Supabase schreiben. Ein wiederholter Lauf derselben Woche ersetzt die Ausgabe. |
| `pipeline/mail.py` | Die Mail mit den drei wichtigsten Punkten und einem Link zur App. Versand über SMTP bei Strato. |

Supabase-Projekt: `dnqkvqixglstkgxayxoq`.

Repo-Secrets:
- `ANTHROPIC_API_KEY`
- `SUPABASE_URL`
- `SUPABASE_SERVICE_KEY`
- `APP_LINK`
- `MAIL_TO`
- `SMTP_USER`
- `SMTP_PASS`

Die Werte der Secrets und die Mail-Adresse des Vaters gehören nie ins Repo, denn das Repo ist öffentlich.

## Hinweise

- iPhone: Zuerst den Link aus der Mail in Safari öffnen und erst danach „Zum Home-Bildschirm“ wählen, sonst fehlt dem Symbol der Schlüssel. Als Rückfall hat der Startbildschirm ein Feld, in das man den Link einfügen kann.
- Der Token des Vaters steht in Supabase in der Tabelle `nw_readers`.
- Die Inhalte werden in den nächsten Wochen mit seinen Rückmeldungen nachgeschärft.

## Keep-alive (09.12.2026)

Supabase pausiert kostenlose Projekte nach 7 Tagen ohne Aktivität. Seit 06.12. lief täglich ein Lese-Ping, alle
Läufe grün (zuletzt 09.12.). Beim Kinozettel wurde trotz Lese-Ping pausiert, deshalb jetzt zweimal täglich ein echter
Schreibzugriff: RPC `nw_ping` aktualisiert die eine Zeile in `nw_heartbeat`. `supabase/heartbeat.sql` hat Jan am
09.12. ausgeführt, der Testlauf danach hat den Herzschlag geschrieben. Fehlt `nw_ping` einmal, schreibt der Workflow
ersatzweise eine Testzeile in `nw_missing` und löscht sie wieder (gelbe Warnung). Kommt gar kein Schreibzugriff
durch, wird der Lauf rot.

## Laufprotokoll

Teilausfälle werden seit 09.12. automatisch in `stats.incomplete` geschrieben und in App und Mail angezeigt. Hier
kurz festhalten, was auffällt.

| Ausgabe | Lauf | Ergebnis |
|---|---|---|
| 2026-W48 | 22.11. | ok, 15 + 40, 2 Fortbildungen, 0,87 $. PDI 0 Treffer, ClinicalTrials.gov 1 |
| 2026-W49 | 29.11. | teilweise: **BMJ-Feed 404** (unbemerkt), PDI 0, ClinicalTrials.gov 0. 15 + 40, 5 Fortbildungen, 1,16 $ |
| 2026-W50 | 06.12. | teilweise: **BMJ-Feed 404**, ClinicalTrials.gov 0, PDI 3. 15 + 40, 2 Fortbildungen, 0,69 $ |

## Geprüft am 09.12.2026

- **BMJ-Feed entfernt.** BMJ hat seine RSS-Adressen abgeschaltet (alle `bmj.com/rss/…` liefern 404, ein Ersatz-Feed
  war nicht zu finden). BMJ-Artikel kommen weiter über PubMed, das BMJ vollständig indexiert, nur ein paar Tage später.
- **ClinicalTrials.gov ist nicht kaputt.** Die Abfrage (neu veröffentlichte Ergebnisse zu Nierenthemen) funktioniert,
  es gibt nur wenige: 8 im ganzen November, in der Woche 29.11.–05.12. tatsächlich 0. Deshalb gilt 0 dort nicht als Ausfall.

## Offen / Ideen

- [ ] Prüfen, ob `ANTHROPIC_API_KEY` auf den Schlüssel des Vaters umgestellt ist. Das war für den 21.11. geplant.
- [ ] Inhalte nach dem Feedback des Vaters anpassen, zum Beispiel die Gewichtung, die Quellen und die Länge.
- [ ] Einen Feed zur Arzneimittelsicherheit finden (FDA, BfArM). Die bisherigen Adressen waren tot.
- [ ] PDI-Feed beobachten: lieferte lange 0 Treffer, am 06.12. erstmals 3.
- [ ] Eigene PDFs an Einträge hängen.
- [ ] Die Zeitschriftenliste, die er über die DGfN-Mitgliedschaft bekommt, als Quellen ergänzen.
