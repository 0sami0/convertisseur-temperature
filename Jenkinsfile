pipeline {
    agent any

    environment {
        IMAGE_NAME = 'samihil/convertisseur-temperature'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Installation') {
            steps {
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install --upgrade pip
                    pip install -r requirements.txt
                '''
            }
        }

        stage('Tests unitaires') {
            steps {
                sh '''
                    . venv/bin/activate
                    mkdir -p rapports
                    pytest -v --junitxml=rapports/junit.xml
                '''
            }
            post {
                always {
                    junit 'rapports/junit.xml'
                }
            }
        }

        stage('Build image') {
            steps {
                sh '''
                    docker build -t "${IMAGE_NAME}:${BUILD_NUMBER}" -t "${IMAGE_NAME}:latest" .
                '''
            }
        }

        stage('Test de l\'image') {
            steps {
                sh '''
                    docker run -d --name "test-convertisseur-${BUILD_NUMBER}" "${IMAGE_NAME}:${BUILD_NUMBER}"
                    ok=0
                    for i in 1 2 3 4 5 6 7 8 9 10; do
                        if docker exec "test-convertisseur-${BUILD_NUMBER}" python -c "import urllib.request; assert urllib.request.urlopen('http://localhost:8501/_stcore/health').status == 200"; then
                            ok=1
                            break
                        fi
                        sleep 2
                    done
                    [ "$ok" -eq 1 ]
                '''
            }
            post {
                always {
                    sh 'docker rm -f "test-convertisseur-${BUILD_NUMBER}" || true'
                }
            }
        }

        stage('Push Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_TOKEN')]) {
                    sh '''
                        echo "$DOCKER_TOKEN" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push "${IMAGE_NAME}:${BUILD_NUMBER}"
                        docker push "${IMAGE_NAME}:latest"
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
    }
}