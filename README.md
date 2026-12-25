# CSC418 Assignment 4 - Student Records on K3s with monitoring

Muhammad Ahmad (FA23-BDS-048)

Student Records is a Flask web app (gunicorn) that saves students (name, roll no, course) in MySQL.

* `RESPONSE_DELAY` - seconds the home page waits before responding (must be `0` normally)
* `app/`, `Dockerfile` - web server image `ahmadkhan0901/student-records-a4`
* `k8s/` - Deployment + Service (NodePort) for web and database, MySQL PVC, HPA
* `monitoring/` - `prometheus.yml`, `alerts.yml`, `alertmanager.yml` (password masked) and the Docker commands
* `Jenkinsfile` - on every push: build the image with the current `RESPONSE_DELAY`, push it to Docker Hub
  and roll it out on the K3s cluster with `kubectl set image`

| Service | URL |
|---|---|
| Web app | http://3.105.236.221:30080 |
| Prometheus | http://3.105.236.221:9090 |
| Grafana | http://3.105.236.221:3000 |
