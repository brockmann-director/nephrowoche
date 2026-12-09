# NephroWoche

Wöchentlicher Überblick über neue Studien und Meldungen aus der Nephrologie (Schwerpunkt Dialyse und
Peritonealdialyse), auf Deutsch zusammengefasst und nach Praxisrelevanz sortiert. Eine Web-App für einen Leser,
läuft im Browser am PC und als App-Symbol auf dem iPhone.

- **App:** `index.html` auf GitHub Pages. Sieht nur etwas, wer den persönlichen Link (`?k=…`) hat.
  Beispielausgabe ohne Link: `…/nephrowoche/?demo`
- **Daten:** eigenes Supabase-Projekt (`supabase/setup.sql`). Merken, Gelesen und Hinweise laufen über Funktionen,
  die den Link-Schlüssel prüfen; die Tabellen selbst sind von außen gesperrt.
- **Wochenlauf:** `.github/workflows/weekly.yml`, sonntags ca. 2 Uhr nachts:
  1. sammelt die letzten 7 Tage aus PubMed, Europe PMC (Preprints), ClinicalTrials.gov und den Feeds in `pipeline/feeds.json`,
  2. Claude Haiku bewertet alle Einträge nach Praxisrelevanz (PD und Peritonitis zuerst),
  3. Merkliste und Gelesen-Häkchen verschieben die Gewichte (Interessenprofil, kein Modelltraining),
  4. Claude Opus fasst die 10 bis 15 wichtigsten zusammen (Message Batch, halber Preis), der Rest kommt mit einem Satz in die Liste,
  5. sucht passende deutsche Online-Fortbildungen,
  6. schreibt alles nach Supabase.
- **Montags-Mail:** `.github/workflows/mail.yml`, montags 7 Uhr: drei wichtigste Punkte und Link.

Zusammenfassungen entstehen nur aus Abstracts bzw. Meldungstexten. Jeder Eintrag verlinkt die Quelle; Dosierungen
nennt die App nie selbst, sondern verweist auf Fachinformation und dosing.de.

## Wiederkehrende Abläufe

| Wann (Berlin) | Workflow | Was |
|---|---|---|
| So ca. 2 Uhr | Wochenlauf | Ausgabe der Woche bauen (Schritte oben) |
| Mo 7 Uhr | Montags-Mail | Mail, wenn die neueste Ausgabe höchstens 3 Tage alt ist und noch nicht gemailt wurde |
| täglich ca. 5:17 und 17:47 | Datenbank wach halten | schreibt per `nw_ping` einen Herzschlag nach Supabase, damit das kostenlose Projekt nicht pausiert |

Reihenfolge der Quellen im Wochenlauf: PubMed → Europe PMC (Preprints) → ClinicalTrials.gov → Feeds aus
`pipeline/feeds.json`. Bei Dubletten gewinnt der begutachtete PubMed-Eintrag.

Rückfälle:
- Eine Quelle antwortet nicht: drei Versuche, danach läuft der Rest weiter; die Quelle steht in `stats.failed`
  (technisch) und `stats.incomplete` (für den Leser, in App und Mail sichtbar).
- PubMed oder Preprints liefern 0 Treffer: gilt als Teilausfall und wird ebenso vermerkt.
- Batch zu langsam (über 4 Stunden): wird abgebrochen, der Rest direkt zusammengefasst. Was dann noch fehlt, bekommt
  das Abzeichen „Zusammenfassung fehlt“ und einen ehrlichen Satz statt eines leeren Textes.
- Fortbildungssuche fällt aus: Ausgabe erscheint ohne Termine, mit Hinweis.
- Wochenlauf fällt ganz aus: keine Mail (Ausgabe älter als 3 Tage); die App sagt nach 8 Tagen, dass die neue Ausgabe fehlt.
- Keep-alive: fehlt `nw_ping` noch, schreibt er eine Testzeile in `nw_missing` und löscht sie wieder; klappt gar
  nichts, wird der Lauf rot.

Jeder Wochenlauf schreibt auf seine Übersichtsseite in GitHub (Actions → Lauf öffnen) eine Tabelle mit den Treffern
je Quelle und die Teilausfälle.

## Einrichtung (einmalig)

1. **Supabase:** neues Projekt „nephrowoche“ anlegen (Region Frankfurt). Im SQL Editor den Inhalt von
   `supabase/setup.sql` einfügen und ausführen. Die letzte Zeile zeigt den Link-Schlüssel (`token`).
2. **App-Zugang:** in Supabase unter *Project Settings → API* die Project URL und den *publishable/anon key*
   in `config.js` eintragen.
3. **GitHub Pages:** *Settings → Pages → Deploy from a branch → main / (root)*.
   Persönlicher Link: `https://brockmann-director.github.io/nephrowoche/?k=<token>`
4. **Geheimnisse** unter *Settings → Secrets and variables → Actions → New repository secret*:

   | Name | Inhalt |
   |---|---|
   | `ANTHROPIC_API_KEY` | API-Schlüssel aus der Claude Console (später der eigene Schlüssel des Lesers) |
   | `SUPABASE_URL` | Project URL |
   | `SUPABASE_SERVICE_KEY` | *secret/service_role key* (nie in den Code!) |
   | `APP_LINK` | der persönliche Link aus Schritt 3 |
   | `MAIL_TO` | Empfängeradresse |
   | `SMTP_USER`, `SMTP_PASS` | Adresse und Passwort des Postfachs, über das die Mail verschickt wird |
   | `SMTP_HOST`, `SMTP_PORT`, `MAIL_FROM` | optional, Standard: `smtp.strato.de`, `465`, Absender = `SMTP_USER` |
   | `MAIL_BCC` | optional, Kopie an sich selbst |

5. **Test:** *Actions → Wochenlauf → Run workflow*. Mit Häkchen „Nur Quellen testen“ werden nur die Quellen
   abgerufen (ohne Kosten). Ohne Häkchen läuft die echte Ausgabe (meist 20 bis 60 Minuten wegen des Batches).
   Danach *Actions → Montags-Mail → Run workflow* schickt die Mail sofort.

## Kosten

Pro Woche grob 0,50 bis 1,50 $ KI-Kosten (Vorauswahl von ca. 1.000 Abstracts mit Haiku für wenige Cent,
10 bis 15 Zusammenfassungen mit Opus im Batch, eine Websuche für Fortbildungen). Die Zahl steht nach jedem Lauf
im Log und in `nw_issues.stats.cost_usd`. GitHub Actions und Pages sind für öffentliche Repos kostenlos.
Im Repo steht nur Code; Inhalte, Merkliste und Link-Schlüssel liegen in Supabase und in den Geheimnissen.

## Hinweise „Fehlt etwas?“

Landen in der Tabelle `nw_missing` (Supabase → Table Editor).
