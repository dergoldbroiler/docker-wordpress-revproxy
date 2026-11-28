# docker-wordpress-revproxy

WordPress läuft als offizielles PHP-Apache-Image in Minikube. Davor steht ein Nginx-Reverse-Proxy. MySQL bleibt im Cluster und hat keinen Host-Port.

| Dienst | Image | Erreichbar |
| --- | --- | --- |
| Reverse Proxy | `nginx:1.28-alpine` | `http://127.0.0.1:8080` |
| WordPress | `wordpress:7.1.5-php8.3-apache` | nur im Cluster, über den Proxy |
| Datenbank | `mysql:8.4` | nur im Cluster, Service `db` |

Lokal stellt Docker Desktop die Container-Engine. Minikube nutzt sie mit `--driver=docker`.

## Start

```bash
minikube start --driver=docker
kubectl apply -k k8s
kubectl -n wordpress rollout status deployment/wordpress
kubectl -n wordpress port-forward svc/proxy 8080:80
```

Die Seite ist unter [http://127.0.0.1:8080](http://127.0.0.1:8080). Port 8080 gehört dem Proxy.

Die Werte in `k8s/secret.yaml` gelten nur für diese lokale Entwicklungsumgebung:

- Datenbankbenutzer: `wordpress`
- Datenbankpasswort: `wordpress`
- Datenbankname: `wordpress`

Beim ersten Aufruf erscheint die WordPress-Installation.

`bash .cursor/install.sh` installiert Docker, kubectl und Minikube. `bash .cursor/start.sh` startet den Cluster und hält den Port-Forward im Vordergrund.
