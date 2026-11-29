# docker-wordpress-revproxy

## Cursor Cloud specific instructions

- Lokal ist Docker Desktop die Engine. Minikube startet mit `--driver=docker`. Auf diesem Linux-Agent übernimmt derselbe Docker-Treiber, weil Docker Desktop hier nicht läuft.
- `bash .cursor/install.sh` installiert Docker (fuse-overlayfs, iptables-legacy), kubectl und Minikube. Der Befehl ist idempotent und startet den Cluster nicht.
- `bash .cursor/start.sh` startet den Docker-Daemon, dann `minikube start --driver=docker`, wendet `k8s/` an und hält `kubectl port-forward` auf `127.0.0.1:8080`. In einer Container-Umgebung setzt das Skript `--force`.
- Die Anwendung ist der Nginx-Proxy. WordPress (PHP-Apache) und MySQL haben keine Host-Ports.
- Prüfen: `curl -fsS http://127.0.0.1:8080/healthz` antwortet `ok`. `curl -fsS -D - http://127.0.0.1:8080/` liefert die WordPress-Installation oder die Startseite.
- Zugangsdaten in `k8s/secret.yaml` gelten nur für diese Entwicklungsumgebung.
