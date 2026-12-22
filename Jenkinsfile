pipeline {
    agent any

    tools {
        maven 'maven'
    }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timestamps()
    }

    triggers {
        githubPush()
    }

    environment {
        IMAGE_NAME = 'lachgar/pos:latest'
        CONTAINER_NAME = 'test-pos'
        HOST_PORT = '8585'
        APP_PORT = '8282'
    }

    stages {
        stage('Git Clone') {
            steps {
                // Le dépôt et la branche viennent de la configuration SCM du job.
                checkout scm
            }
        }

        stage('Build') {
            steps {
                dir('POV-JAVA') {
                    bat 'mvn -B clean install'
                }
            }
            post {
                always {
                    junit testResults: 'POV-JAVA/target/surefire-reports/*.xml', allowEmptyResults: true
                }
                success {
                    archiveArtifacts artifacts: 'POV-JAVA/target/Point-of-sale-*.jar', fingerprint: true
                }
            }
        }

        stage('Create Docker Image') {
            steps {
                dir('POV-JAVA') {
                    bat 'docker version'
                    bat 'docker build -t %IMAGE_NAME% .'
                }
            }
        }

        stage('Run') {
            steps {
                // Nettoyage du seul conteneur du TP, si présent.
                bat '''
@echo off
docker container inspect "%CONTAINER_NAME%" >nul 2>&1
if not errorlevel 1 (
    docker rm -f "%CONTAINER_NAME%"
    if errorlevel 1 exit /b 1
)
docker run --name "%CONTAINER_NAME%" -d -p 127.0.0.1:%HOST_PORT%:%APP_PORT% "%IMAGE_NAME%"
if errorlevel 1 exit /b 1
docker ps --filter "name=%CONTAINER_NAME%"
'''
                // Un conteneur lancé n'est pas forcément une application opérationnelle.
                bat 'powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File scripts\\smoke-test.ps1'
            }
            post {
                failure {
                    bat(returnStatus: true, script: 'docker logs --tail 80 %CONTAINER_NAME%')
                }
            }
        }
    }

    post {
        success {
            echo "Application disponible sur http://localhost:${env.HOST_PORT}/"
        }
        failure {
            echo 'Le pipeline a échoué : lire Console Output et les rapports de tests.'
        }
    }
}
