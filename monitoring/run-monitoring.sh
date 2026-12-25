#!/bin/bash
# Docker commands used to run the monitoring stack on the K3s master
# (config files are in /opt/monitoring on the master)
docker network create monitoring
docker volume create prometheus_data
docker volume create grafana_data

docker run -d --name prometheus --restart unless-stopped --network monitoring \
  -p 9090:9090 \
  -v /opt/monitoring/prometheus.yml:/etc/prometheus/prometheus.yml:ro \
  -v /opt/monitoring/alerts.yml:/etc/prometheus/alerts.yml:ro \
  -v prometheus_data:/prometheus \
  prom/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/prometheus \
  --storage.tsdb.retention.time=30d \
  --web.enable-lifecycle

docker run -d --name alertmanager --restart unless-stopped --network monitoring \
  -p 9093:9093 \
  -v /opt/monitoring/alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro \
  prom/alertmanager

# Blackbox exporter on the host network, so its probes reach the NodePorts directly
docker run -d --name blackbox --restart unless-stopped --network host \
  prom/blackbox-exporter

docker run -d --name grafana --restart unless-stopped --network monitoring \
  -p 3000:3000 \
  -v grafana_data:/var/lib/grafana \
  -e GF_SECURITY_ADMIN_PASSWORD="$GRAFANA_ADMIN_PASSWORD" \
  -e GF_USERS_ALLOW_SIGN_UP=false \
  grafana/grafana
