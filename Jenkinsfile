// CSC418 Assignment 4 - Jenkins pipeline (Muhammad Ahmad, FA23-BDS-048)
// Trigger : GitHub webhook on push to this repository
// Stages  : checkout -> build web image (with RESPONSE_DELAY) -> push to Docker Hub
//           -> roll it out on the K3s cluster (kubectl set image) -> verify
// Jenkins runs on the K3s master and reaches the cluster with /etc/rancher/k3s/k3s.yaml
pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 20, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    triggers {
        githubPush()
    }

    environment {
        IMAGE      = 'ahmadkhan0901/student-records-a4'
        KUBECONFIG = '/etc/rancher/k3s/k3s.yaml'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    env.DELAY = readFile('RESPONSE_DELAY').trim()
                    env.TAG   = "${env.BUILD_NUMBER}-${env.GIT_COMMIT.take(7)}"
                    echo "RESPONSE_DELAY = ${env.DELAY} second(s), image tag = ${env.TAG}"
                }
            }
        }

        stage('Build web server image') {
            steps {
                sh 'docker build -t $IMAGE:$TAG -t $IMAGE:latest .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'DH_USER',
                                                  passwordVariable: 'DH_PASS')]) {
                    sh '''
                        echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE:$TAG
                        docker push $IMAGE:latest
                    '''
                }
            }
        }

        stage('Roll out on K3s') {
            steps {
                sh '''
                    # first run only: create everything from the YAML files
                    kubectl get deployment web-server >/dev/null 2>&1 || kubectl apply -f k8s/
                    kubectl set image deployment/web-server web=$IMAGE:$TAG
                    kubectl annotate deployment/web-server kubernetes.io/change-cause="RESPONSE_DELAY=$DELAY image=$IMAGE:$TAG" --overwrite
                    kubectl rollout status deployment/web-server --timeout=300s
                    kubectl get pods -l app=web-server -o wide
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    for i in $(seq 1 20); do
                        if curl -fs http://localhost:30080/health; then echo; echo "Web app is up"; exit 0; fi
                        sleep 3
                    done
                    exit 1
                '''
            }
        }
    }

    post {
        always {
            sh '''
                docker logout || true
                # keep only the 3 newest image tags on the master (saves disk)
                docker images $IMAGE --format '{{.Tag}}' | grep -v '^latest$' | sort -t- -k1 -n -r | tail -n +4 | xargs -r -I{} docker rmi $IMAGE:{} || true
                docker image prune -f || true
            '''
        }
    }
}
