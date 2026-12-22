pipeline {
    agent any

    triggers {
        pollSCM('* * * * *')          // check GitHub every minute for new commits
    }

    environment {
        N        = '197'
        APP      = "shopcalc-${N}"
        PORT     = '8197'             // 8000 + N
        REG_NO   = 'FA23-BSE-197'
        IMAGE    = "shopcalc-${N}:${BUILD_NUMBER}"
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {
        stage('Build') {
            steps { sh 'mvn -B -q clean compile' }
        }
        stage('Test') {
            steps { sh 'mvn -B test' }
            post {
                always { junit 'target/surefire-reports/*.xml' }
            }
        }
        stage('Package') {
            steps {
                sh 'mvn -B -DskipTests package'
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }
        stage('Docker Image') {
            steps { sh 'docker build -t $IMAGE -t shopcalc-$N:latest .' }
        }
        stage('Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: "Deploy ${IMAGE} to port ${PORT}?", ok: 'Deploy'
                }
            }
        }
        stage('Deploy') {
            steps {
                sh '''
                  docker rm -f $APP || true
                  docker run -d --name $APP --restart unless-stopped \
                    -e REG_NO=$REG_NO -p $PORT:8080 $IMAGE
                '''
            }
        }
        stage('Smoke Test') {
            steps {
                sh '''
                  for i in $(seq 1 20); do
                    curl -sf http://localhost:$PORT/health >/dev/null && break
                    sleep 2
                  done
                  check() {
                    got=$(curl -sf "http://localhost:$PORT/score?x=$1" | tr -d '[:space:]')
                    echo "score($1) expected=$2 got=$got"
                    [ "$got" = "$2" ] || { echo "SMOKE TEST FAILED for x=$1"; exit 1; }
                  }
                  check 5 52      # 10*5 + 2
                  check 13 132    # 10*13 + 2
                '''
            }
        }
    }

    post {
        success { echo "SUCCESS: ${IMAGE} is live on port ${PORT} (build #${BUILD_NUMBER})" }
        failure { echo "FAILURE: build #${BUILD_NUMBER} failed - the previously deployed version keeps running" }
        always  { sh 'docker image prune -f' }
    }
}
