pipeline {
    agent any

    environment {
        IMAGE = 'spring-docker-demo'
        TAG = "${env.BUILD_NUMBER}"
        PORT = '8081'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Test') {
            steps {
                script {
                    docker.image('maven:3.9-eclipse-temurin-21').inside {
                        sh 'mvn -B -ntp clean package -DskipTests'
                    }
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh "docker build -t ${IMAGE}:${TAG} ."
            }
        }

        stage('Deploy') {
            steps {
                script {
                    // Αν τρέχει ήδη παλιό container, το σταματάμε
                    sh """
                    if [ \$(docker ps -q -f name=${IMAGE}) ]; then
                        echo "Stopping old container..."
                        docker stop ${IMAGE}
                        docker rm ${IMAGE}
                    fi

                    echo "Starting new container..."
                    docker run -d --name ${IMAGE} -p ${PORT}:8080 ${IMAGE}:${TAG}
                    docker ps | grep ${IMAGE}
                    """
                }
            }
        }
    }

    post {
        success {
            echo "✅ Deployment complete! App should be available at http://localhost:${PORT}/hello"
        }
        failure {
            echo "❌ Build failed — check logs for details."
        }
    }
}
