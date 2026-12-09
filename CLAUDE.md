# NephroWoche – Regeln für Claude

- Jan (Regisseur) schreibt Deutsch, Antworten und UI-Texte auf Deutsch. Leser der App ist Jans Vater (Nephrologe, eigenes Dialysezentrum, Schwerpunkt PD und Peritonitis).
- Neuer Thread: zuerst `STATUS.md` lesen (aktueller Stand, offene Punkte, Laufprotokoll). Bei einem neuen Thread erst nur Punkte sammeln, gebaut wird erst, wenn Jan „los“ sagt.
- `STATUS.md` ist der aktuelle Stand und wird am Ende jeder Sitzung aktualisiert. Diese Datei hier enthält nur feste Regeln.
- Keine erfundenen Fakten. Was nicht geprüft ist, wird als ungeprüft benannt. Dosierungen nennt die App nie selbst (Verweis auf Fachinfo / dosing.de).
- Das Repo ist **öffentlich**: keine persönlichen Links (`?k=…`), keine Tokens, keine Secrets, keine Mail-Adresse des Vaters, keine Patientendaten – auch nicht in Commits, Issues oder Logs.

## Aufbau in Kürze

- App: `index.html` + `config.js` (Supabase-URL und publishable key, die dürfen öffentlich sein) auf GitHub Pages. `?demo` = Beispielausgabe aus `demo.js`.
- Datenbank: Supabase-Projekt `dnqkvqixglstkgxayxoq`, Schema in `supabase/setup.sql` (RLS dicht, Zugriff nur über `nw_*`-RPCs). Aus der Cloud-Umgebung von Claude ist supabase.co gesperrt: SQL führt Jan im SQL Editor aus.
- Pipeline: `pipeline/` (Python), Ablauf und Rückfälle siehe README, Abschnitt „Wiederkehrende Abläufe“.

## Starten und prüfen

- Wochenlauf: Actions → „Wochenlauf“ → Run workflow. Häkchen „Nur Quellen testen“ = ohne KI und Datenbank (kostenlos). Ohne Häkchen ersetzt er die Ausgabe der laufenden Woche.
- Mail: Actions → „Montags-Mail“ → Run workflow (`force` = sofort, auch wenn schon gemailt). Geht an den Vater, also nur nach Absprache mit Jan.
- Keep-alive: Actions → „Datenbank wach halten“ → Run workflow.
- Ergebnis eines Laufs: Übersichtsseite des Laufs (Quellen-Tabelle, Teilausfälle) oder `gh api repos/brockmann-director/nephrowoche/actions/runs/<id>/logs`.

## Nicht anfassen ohne Jan

- Secrets (`ANTHROPIC_API_KEY` läuft auf den Schlüssel des Vaters), Zeitpläne von Wochenlauf und Mail, die Tabelle `nw_readers` (Token des Vaters), bestehende Daten in Supabase.
- Kein manueller Mail-Versand und kein voller Wochenlauf ohne Jans Okay (kostet Geld bzw. erreicht den Vater).

## Ehrlich bei Teilausfällen

- Fällt eine Quelle, die Zusammenfassung oder die Fortbildungssuche aus, schreibt der Wochenlauf das in `stats.incomplete`; App und Mail zeigen es an. Nichts stillschweigend weglassen.
- Wenn ein Lauf nur teilweise geklappt hat oder ganz ausgefallen ist: im Laufprotokoll in `STATUS.md` vermerken.
