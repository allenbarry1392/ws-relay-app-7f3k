#!/bin/sh
set -e
PORT="${PORT:-10000}"
UUID="${UUID:?UUID required}"
WS_PATH="${WS_PATH:?WS_PATH required}"
mkdir -p /tmp/client /tmp/proxy /tmp/fastcgi /tmp/uwsgi /tmp/scgi
cat > /tmp/config.json <<EOF
{"log":{"loglevel":"warning"},"inbounds":[{"port":10001,"listen":"127.0.0.1","protocol":"vless","settings":{"clients":[{"id":"$UUID"}],"decryption":"none"},"streamSettings":{"network":"ws","wsSettings":{"path":"$WS_PATH"}}}],"outbounds":[{"protocol":"freedom"}]}
EOF
cat > /tmp/nginx.conf <<EOF
pid /tmp/nginx.pid;
error_log /dev/stderr;
events { worker_connections 1024; }
http {
  access_log /dev/stdout;
  client_body_temp_path /tmp/client;
  proxy_temp_path /tmp/proxy;
  fastcgi_temp_path /tmp/fastcgi;
  uwsgi_temp_path /tmp/uwsgi;
  scgi_temp_path /tmp/scgi;
  server {
    listen $PORT;
    location = / { default_type text/plain; return 200 "ok"; }
    location = /healthz { default_type text/plain; return 204; }
    location $WS_PATH {
      proxy_pass http://127.0.0.1:10001;
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
      proxy_read_timeout 86400s;
      proxy_send_timeout 86400s;
    }
  }
}
EOF
xray run -config /tmp/config.json &
exec nginx -c /tmp/nginx.conf -g 'daemon off;'
