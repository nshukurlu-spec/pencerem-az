# pencerem.az — statik sayt üçün yüngül nginx image
FROM nginx:1.28-alpine

LABEL org.opencontainers.image.title="pencerem.az" \
      org.opencontainers.image.description="PVC pəncərə, duş kabina və cambalkon kalkulyatoru" \
      org.opencontainers.image.source="https://github.com/nshukurlu-spec/pencerem-az"

# Öz nginx konfiqurasiyamız (loglar stdout/stderr-ə gedir)
COPY nginx.conf /etc/nginx/nginx.conf
RUN rm -f /etc/nginx/conf.d/*.conf

# Saytın özü (tək fayl)
COPY index.html /usr/share/nginx/html/index.html

# Əlavə təhlükəsizlik: read-only root fayl sistemi ilə uyğun qovluqlar
RUN mkdir -p /var/cache/nginx /var/run \
 && chown -R nginx:nginx /var/cache/nginx /var/run \
 && chmod -R a+rX /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz >/dev/null 2>&1 || exit 1

CMD ["nginx", "-g", "daemon off;"]
