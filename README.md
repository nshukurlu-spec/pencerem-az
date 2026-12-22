# pencerem.az

Tək fayllı (single-file) statik veb sayt: **pencerem.az** — PVC pəncərə, duş kabina və cambalkon sistemləri üçün interaktiv kalkulyator və sifariş axını.

## Xüsusiyyətlər
- Saf **HTML + CSS + Vanilla JS** (framework yoxdur, yalnız Google Fonts)
- Tam responsiv (360px+ mobil, planşet, desktop)
- 5 kateqoriya, 6 addımlı konfiqurator: PVC pəncərə, PVC qapı, balkon bloku, duş kabina, cambalkon
- Canlı SVG önizləmə (şüşə parıltısı, göz açılma rejimləri, 3D duş, cambalkon qanadları)
- Qiymət kalkulyatoru, səbət (localStorage), mobil bottom-sheet, WhatsApp sifarişi
- Usta üçün texniki sifariş vərəqi (`?sifaris=...` linki, çap/PDF)
- Light/Dark rejim, scroll-spy, reveal animasiyaları, toast bildirişləri
- Konfiqurasiya, səbət və müştəri formu `localStorage`-də yadda saxlanılır
- Loglar həm `docker logs`, həm də host-dakı `logs/access.log` və `logs/error.log` fayllarında saxlanılır

## Lokal işlətmə (Docker + nginx)
```bash
cp .env.example .env
make up        # http://localhost:8080
make logs      # Docker loglarını canlı izlə
make logs-files # host-dakı logs/*.log fayllarını izlə
make health    # /healthz
make down
```
Ətraflı: [DEPLOY.md](DEPLOY.md)

## Vercel
Repozitoriyanı Vercel-ə import edin (Framework: Other, Build Command: boş, Output: `.`).
`vercel.json` təhlükəsizlik header-lərini əlavə edir.

## Fayl strukturu
- `index.html` — bütün sayt
- `nginx.conf`, `Dockerfile`, `docker-compose.yml`, `Makefile` — Docker/nginx
- `logs/` — konteyner silinsə də qalan access/error logları (git-ə düşmür)
- `vercel.json` — Vercel header-ləri
- `DEPLOY.md` — deploy təlimatı
- `scripts/rootless/` — bu VM üçün rootless Docker qeydləri və köməkçi fayllar
