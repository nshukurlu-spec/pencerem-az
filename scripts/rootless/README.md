# Rootless Docker (bu VM üçün)

Bu layihə adi halda `make up` ilə istənilən Docker mühitində işləyir. Bu VM-də `sudo` parolu olmadığı üçün Docker **rootless rejimdə** `vboxuser` altında qurulub və `docker` əmri `/usr/local/bin/docker` wrapper-i vasitəsilə bütün terminallarda əlçatandır.

## Quraşdırma xülasəsi
| Komponent | Yer |
|---|---|
| Docker Engine 29.10.2 (static) | `~/.local/rootless/bin/` (`docker`, `dockerd`, `containerd`, `runc`) |
| Rootless extras (RootlessKit 3.4) | `~/.local/rootless/bin/` (`rootlesskit`, `dockerd-rootless.sh`) |
| Compose v5.8.1 / Buildx v0.39.1 | `~/.local/rootless/bin/`, `~/.docker/cli-plugins/` |
| `slirp4netns` + `fuse-overlayfs` | `~/.local/rootless/bin/` (Ubuntu `.deb`-lərdən çıxarılıb) |
| `newuidmap` / `newgidmap` (setuid root) | `~/.local/rootless/bin/` — `/etc/subuid` və `/etc/subgid`-dəki `100000:65536` aralığını xəritələyir |
| CLI wrapper | `/usr/local/bin/docker` |
| Mühit faylı | `~/.local/bin/rootless-docker-env.sh` |
| İdarəetmə | `~/.local/bin/rootless-docker-ctl {start|stop|restart|status|logs}` |
| systemd user servisi | `~/.config/systemd/user/docker-rootless.service` (enabled) |

## Niyə `aa-exec -p buildah`?
Ubuntu 26.04-də `kernel.apparmor_restrict_unprivileged_userns=1` olduğu üçün adi istifadəçi prosesi user namespace yarada bilmir. Sistemdə hazır olan `buildah` AppArmor profili (`userns,` icazəsi ilə, unconfined) `aa-exec` vasitəsilə tətbiq olunur — bax: `scripts/rootless/docker-rootless.service`.

## Niyə `DETACH_NETNS=false`?
`detach-netns=true` ilə bridge şəbəkəsində konteynerin xarici şəbəkəyə çıxışı işləmirdi (`failed to restore thread's network namespace`). `false` olduqda `slirp4netns` netns daxilində NAT düzgün işləyir: konteyner DNS + HTTP çıxışı və port forward (`8080 -> 80`) yoxlanılıb.

## Gündəlik istifadə
```bash
cd ~/pencerem-az
make up        # image qur + konteyneri başlat
make logs      # canlı loglar (nginx access logları)
make logs-files # host-dakı logs/access.log və error.log
make health    # /healthz -> ok
make ps        # healthy statusu
make down      # dayandır

docker ps
docker logs -f pencerem-az
docker compose logs -f --tail=100
~/.local/bin/rootless-docker-ctl status
```

## Adi maşında (sudo ilə) rootless Docker
```bash
sudo apt-get install -y uidmap slirp4netns fuse-overlayfs
curl -fsSL https://get.docker.com/rootless | sh
```
Bu halda `aa-exec` və əl ilə `DETACH_NETNS=false` lazım deyil.
