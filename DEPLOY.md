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
```bash
docker compose logs -f --tail=200
docker logs -f pencerem-az
./scripts/logs.sh          # bütün loglar
./scripts/logs.sh web      # yalnız HTTP access loglar
```
`nginx.conf` access logları **stdout**-a, xətaları **stderr**-ə yazır — `docker logs` dərhal göstərir.
Log formatı: `IP - - [tarix] "GET / HTTP/1.1" 200 52640 "-" "brauzer" rt=0.000`

### IP və port
- `nginx.conf` daxilində `listen 80;` yazılıb — **IP sahəsi boşdur**, bütün interfeyslərdə dinləyir.
- `docker-compose.yml` portu: `${HOST_IP:-}:${APP_PORT:-8080}:80` — host IP boş = `0.0.0.0`.
- Yalnız lokal üçün `.env`-də `HOST_IP=127.0.0.1` yazın.
- Başqa port: `APP_PORT=9090 make up` və ya `.env`-də `APP_PORT=9090`.

### Fayllar
| Fayl | Təyinat |
|------|---------|
| `index.html` | Saytın özü (HTML + CSS + JS tək faylda) |
| `nginx.conf` | nginx: gzip, cache, təhlükəsizlik header-ləri, stdout/stderr loglar |
| `Dockerfile` | `nginx:1.27-alpine` əsaslı image, healthcheck |
| `docker-compose.yml` | Port, log rotation, read-only FS, tmpfs |
| `Makefile` | `make up / logs / health / down / rebuild` |
| `scripts/logs.sh` | Log izləmə köməkçisi |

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
~/.local/bin/rootless-docker-ctl status   # daemon statusu (start|stop|restart|logs)
```

- Daemon: `docker-rootless.service` (systemd **user** servisi, enabled). Konteyner `restart: unless-stopped` ilə daemon qalxanda avtomatik başlayır.
- Docker 29.10.2 + Compose v5.8.1 + Buildx, `~/.local/rootless/bin/` daxilində.
- `aa-exec -p buildah` — AppArmor-un unprivileged userns məhdudiyyətini aşmaq üçün.
- `DOCKERD_ROOTLESS_ROOTLESSKIT_DETACH_NETNS=false` — bridge şəbəkəsində konteynerin xarici şəbəkə çıxışı üçün.
- Ətraflı: [`scripts/rootless/README.md`](scripts/rootless/README.md)

> Adi Docker quraşdırılmış maşında (müəllimin kompüteri, VPS və s.) yuxarıdakı rootless qeydləri lazım deyil — `make up` birbaşa işləyir.
