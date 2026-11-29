# Schutz vor automatisierten KI-Angriffen

Stand für Marketing und Technik. Gemeint sind Agentic Offensive Frameworks (AOF), vor denen das BSI am 26. November 2026 gewarnt hat.

## In einem Satz

Ein Angreifer muss kein Experte mehr sein. Ein Programm testet Website, Anmeldungen und vergessene Testseiten automatisch und ohne Pause. Wir schützen die Marke, indem die öffentliche Seite klein, aktuell und vom internen Arbeiten getrennt bleibt.

## Was das für die Website bedeutet

Die öffentliche Seite ist die Kampagnenfläche. Wartungszugang, Datenbank und jede Testumgebung gehören nicht ins Netz. Besucher kommen nur über den Nginx-Proxy. WordPress und die Datenbank haben keinen eigenen Zugang von außen. Sobald die Seite online ist, wird genau dieser eine Eingang geschützt. Der lokale Minikube-Cluster und die Passwörter in `k8s/secret.yaml` bleiben intern.

Diese Maßnahmen erkennen Massenaufrufe und fehlgeschlagene Anmeldungen. Sie kennzeichnen einen Vorfall nicht als „KI“. Dafür gibt es keine verlässliche Signatur. Dieselbe Spur hinterlassen auch klassische Scanner.

## Diese Woche, ohne neue Verträge

- Live-Seite und jede Testadresse nur über den Proxy erreichbar machen. Kein zweiter Wartungszugang aus dem Internet.
- Admin-Zugang mit zweitem Faktor. Kein Benutzername `admin`, kein gemeinsames Marketing-Passwort.
- WordPress, Theme und Plugins aktuell halten. Ungenutztes löschen. Jedes zusätzliche Plugin ist eine weitere Tür.
- `xmlrpc.php` am Proxy sperren und Anmeldungen drosseln.
- Ein Backup ablegen, das nicht nur auf dem Webserver liegt, plus eine kurze Liste: Wer nimmt die Seite offline, wen ruft man an, wo liegt das Backup.

## Diesen Monat

- Cloudflare vor die Domain legen, Tarif Free oder Pro. Pro kostet etwa 20 Euro im Monat und filtert Massenaufrufe, bevor sie den Server erreichen.
- CrowdSec auf dem Proxy. Die Community-Sperrlisten sind kostenlos.
- Getrennte Konten für Redaktion, Agentur und Technik.
- Updates und Backups einmal im Monat prüfen und das Ergebnis in zwei Zeilen festhalten.

## Dauerhaft

- Neue Landingpages und Formulare nur auf derselben Domain. Keine Testadresse in Kampagnen, Anzeigen oder PDF-Links.
- Vor jedem Launch prüfen: nur über die echte Domain erreichbar, Admin mit zweitem Faktor, frisches Backup.
- Einmal im Quartal den Wiederherstellungsfall durchspielen. Ziel ist, die Seite innerhalb einer Stunde wieder online zu haben.

## Werkzeuge und Kosten

| Aufgabe | Werkzeug | Kosten |
| --- | --- | --- |
| Filter vor der Website | Cloudflare Free, bei mehr Traffic Pro | 0 Euro, Pro etwa 20 Euro im Monat |
| Auffällige Aufrufe am Proxy sperren | CrowdSec | 0 Euro |
| Anmeldung mit zweitem Faktor | Plugin wie WP 2FA | 0 Euro |
| Updates und Anmeldeversuche beobachten | Wordfence Free | 0 Euro, Premium etwa 100 Euro im Jahr, optional |
| Backup außerhalb des Servers | Hoster-Backup plus Kopie in günstigem Speicher | wenige Euro im Monat |
| Getrennte Passwörter im Team | Bitwarden | 0 Euro, Teams etwa 4 Euro pro Person und Monat |

Ein rund um die Uhr besetztes Security-Team ändert an dieser Bedrohung wenig. Es zählen die einfachen Maßnahmen, schnell und lückenlos.

## Beitrag des Marketings

- Kampagnen-Links nur auf die echte Domain, nie auf eine Testadresse.
- Zugänge nicht in Chats, Briefings oder Agentur-Dokumenten teilen.
- Formulare und Gewinnspiele nur über die bestehende Seite, nicht über ein zusätzliches Tool mit eigenem Login.
- Bei einem Vorfall: Seite kurz offline, Backup einspielen, Kampagne pausieren, dann wieder live.
