# pencerem.az — Deploy və Docker bələdçisi

## 1. Vercel (statik deploy)
Layihə tam statikdir (`index.html` + `vercel.json`), backend tələb etmir.

**Variant A — GitHub inteqrasiyası:**
1. https://vercel.com/new → GitHub repozitoriyanı import edin: `nshukurlu-spec/pencerem-az`
2. Framework Preset: **Other**
3. Build Command: **boş**
4. Output Directory: **`.`** (default)
5. Deploy

**Variant B — CLI:**
```bash
npm i -g vercel
vercel --prod
```

## 2. Docker + nginx (lokal / VPS)
Bütün konfiqurasiya hazırdır: `Dockerfile`, `nginx.conf`, `docker-compose.yml`.

```bash
cp .env.example .env      # istəyə görə port dəyişin (default 8080)
make up                   # image qur + konteyneri başlat
make logs                 # bütün logları canlı izlə (Ctrl+C)
make health               # http://localhost:8080/healthz yoxla
make down                 # dayandır
```

Və ya birbaşa:
```bash
docker compose up -d --build
docker compose logs -f --tail=100
curl -I http://localhost:8080/
```

### Loglara baxmaq
Loglar **iki yerə** yazılır:
1. **Docker logları** (stdout/stderr) — `docker logs` / `docker compose logs`
2. **Host faylları** — `logs/access.log` və `logs/error.log` (konteyner silinsə də qalır)

```bash
make logs                  # Docker logları, canlı
make logs-files            # host-dakı logs/access.log + error.log, canlı
docker compose logs -f --tail=200
docker logs -f pencerem-az
./scripts/logs.sh          # bütün Docker logları
./scripts/logs.sh web      # yalnız HTTP access logları
./scripts/logs.sh files    # yalnız host log faylları
tail -f logs/access.log    # birbaşa fayl
```
`nginx.conf` access logları həm **stdout**-a, həm `logs/access.log`-a; xətaları həm **stderr**-ə, həm `logs/error.log`-a yazır.
Log formatı: `IP - - [tarix] "GET / HTTP/1.1" 200 248828 "-" "brauzer" rt=0.000`

> `logs/` qovluğu compose-da `/var/log/nginx`-ə mount olunur. `make up` onu avtomatik yaradır.
> Fayllar böyüyərsə təmizləmək üçün: `: > logs/access.log` (konteyner işləyərkən təhlükəsizdir).

### IP və port
- `nginx.conf` daxilində `listen 80;` yazılıb — **IP sahəsi boşdur**, bütün interfeyslərdə dinləyir.
- `docker-compose.yml` portu: `${HOST_IP:-}:${APP_PORT:-8080}:80` — host IP boş = `0.0.0.0`.
- Yalnız lokal üçün `.env`-də `HOST_IP=127.0.0.1` yazın.
- Başqa port: `APP_PORT=9090 make up` və ya `.env`-də `APP_PORT=9090`.

### Fayllar
| Fayl | Təyinat |
|------|---------|
| `index.html` | Saytın özü (HTML + CSS + JS tək faylda) |
| `nginx.conf` | nginx: gzip, cache, təhlükəsizlik header-ləri, stdout/stderr + fayl logları |
| `Dockerfile` | `nginx:1.28-alpine` əsaslı image, healthcheck |
| `docker-compose.yml` | Port, healthcheck, log rotation, `./logs` mount |
| `Makefile` | `make up / logs / logs-files / health / down / rebuild` |
| `scripts/logs.sh` | Log izləmə köməkçisi (Docker və ya fayl rejimi) |

## 3. GitHub-a push
```bash
git add -A
git commit -m "feat: pencerem.az + nginx + docker + vercel"
git push origin main
```


## 4. Rootless Docker (bu VM üçün xüsusi qeyd)
Bu VM-də `sudo` parolu olmadığı üçün Docker rootless rejimdə qurulub və `docker` CLI `/usr/local/bin/docker` wrapper-i ilə bütün terminallarda işləyir.

```bash
docker ps                         # pencerem-az ... Up (healthy) 0.0.0.0:8080->80/tcp
docker logs -f pencerem-az        # canlı nginx access logları
make logs                         # eyni loglar compose vasitəsilə
make logs-files                   # host-dakı logs/*.log faylları
~/.local/bin/rootless-docker-ctl status   # daemon statusu (start|stop|restart|logs)
```

- Daemon: `docker-rootless.service` (systemd **user** servisi, enabled). Konteyner `restart: unless-stopped` ilə daemon qalxanda avtomatik başlayır.
- Docker 29.10.2 + Compose v5.8.1 + Buildx, `~/.local/rootless/bin/` daxilində.
- `aa-exec -p buildah` — AppArmor-un unprivileged userns məhdudiyyətini aşmaq üçün.
- `DOCKERD_ROOTLESS_ROOTLESSKIT_DETACH_NETNS=false` — bridge şəbəkəsində konteynerin xarici şəbəkə çıxışı üçün.
- Ətraflı: [`scripts/rootless/README.md`](scripts/rootless/README.md)

> Adi Docker quraşdırılmış maşında (müəllimin kompüteri, VPS və s.) yuxarıdakı rootless qeydləri lazım deyil — `make up` birbaşa işləyir.
