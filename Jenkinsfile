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
            sh 'mvn -B -ntp test package'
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
        sh "docker rm -f ${IMAGE} || true"
        sh "docker run -d --name ${IMAGE} -p ${PORT}:8080 ${IMAGE}:${TAG}"
      }
    }
  }
}
