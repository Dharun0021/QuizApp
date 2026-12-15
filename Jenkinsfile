pipeline {
    agent any

    environment {
        AWS_REGION  = 'ap-southeast-2'
        ECR_REPO    = '951614974292.dkr.ecr.ap-southeast-2.amazonaws.com/quiz-app'
        IMAGE_TAG   = "v1.${BUILD_NUMBER}"
    }

    stages {
        stage('1. Checkout SCM') {
            steps {
                checkout scm
            }
        }

        stage('2. Docker Build') {
            steps {
                sh 'docker build -t quiz-app:${IMAGE_TAG} .'
            }
        }

        stage('3. Container Smoke Test') {
            steps {
                sh '''
                    docker run -d --name quiz-test-${BUILD_NUMBER} -p 8085:80 quiz-app:${IMAGE_TAG}
                    sleep 3
                    curl -f http://localhost:8085
                '''
            }
            post {
                always {
                    sh 'docker rm -f quiz-test-${BUILD_NUMBER} || true'
                }
            }
        }

        stage('4. Push Image to AWS ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin 951614974292.dkr.ecr.${AWS_REGION}.amazonaws.com
                    docker tag quiz-app:${IMAGE_TAG} ${ECR_REPO}:${IMAGE_TAG}
                    docker tag quiz-app:${IMAGE_TAG} ${ECR_REPO}:latest
                    docker push ${ECR_REPO}:${IMAGE_TAG}
                    docker push ${ECR_REPO}:latest
                '''
            }
        }
    }

    post {
        always {
            sh 'docker image prune -f || true'
        }
    }
}
