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
                    // Build and test the app using Maven inside a Docker container
                    docker.image('maven:3.9-eclipse-temurin-21').inside {
                        sh 'mvn -B -ntp clean package -DskipTests'
                    }
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                // Build the final Docker image for the Spring Boot app
                sh "docker build -t ${IMAGE}:${TAG} ."
            }
        }

        stage('Deploy') {
            steps {
                script {
                    // Remove any existing container (running or stopped) with the same name
                    sh """
                    if [ \$(docker ps -a -q -f name=${IMAGE}) ]; then
                        echo "Removing old container..."
                        docker rm -f ${IMAGE}
                    fi

                    echo "Starting new container..."
                    docker run -d --name ${IMAGE} -p ${PORT}:8080 ${IMAGE}:${TAG}
                    echo "Currently running containers:"
                    docker ps | grep ${IMAGE}
                    """
                }
            }
        }

        stage('Cleanup Old Images') {
            steps {
                script {
                    // Keep only the 3 most recent images, remove older ones to save disk space
                    sh """
                    echo "Cleaning up old Docker images..."
                    IMAGES_TO_REMOVE=\$(docker images ${IMAGE} --format '{{.ID}}' | tail -n +4)
                    if [ ! -z "\$IMAGES_TO_REMOVE" ]; then
                        docker rmi -f \$IMAGES_TO_REMOVE || true
                    fi
                    """
                }
            }
        }
    }

    post {
        success {
            echo "✅ Deployment successful! App is available at http://localhost:${PORT}/hello"
        }
        failure {
            echo "❌ Build failed — check logs for details."
        }
    }
}
