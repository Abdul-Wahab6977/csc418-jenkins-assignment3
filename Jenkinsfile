pipeline {
    agent { label 'fa23-bse-031-linux' }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('* * * * *')   // check GitHub every minute
    }

    environment {
        REPORT_URL = 'http://host.docker.internal:5001/report'
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()   // never reuse an old report
                script {
                    def scmVars = checkout scm
                    env.GITHUB_SHA = scmVars.GIT_COMMIT
                    env.GITHUB_REF_NAME = scmVars.GIT_BRANCH
                }
            }
        }

        stage('Environment Check') {
            steps {
                sh '''
                    echo "Job name     : $JOB_NAME"
                    echo "Build number : $BUILD_NUMBER"
                    echo "Agent name   : $NODE_NAME"
                    node -v
                    npm -v
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm ci --no-audit --no-fund'
            }
        }

        stage('Test') {
            steps {
                // mark the build FAILED but continue, so the report is still archived and sent
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    sh '''
                        export GITHUB_REPOSITORY="$JOB_NAME"
                        export GITHUB_RUN_ID="$BUILD_NUMBER"
                        export GITHUB_RUN_NUMBER="$BUILD_NUMBER"
                        npm run test:local
                    '''
                }
            }
        }

        stage('Generate Report') {
            steps {
                // test-report.json is written from the real test run; verify and show it
                sh '''
                    test -f test-report.json
                    cat test-report.json
                    node -e "const s=require('./test-report.json').summary; console.log('TOTAL='+s.total+' PASSED='+s.passed+' FAILED='+s.failed)"
                '''
            }
        }

        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'test-report.json, test-summary.txt', fingerprint: true
            }
        }

        stage('Send Report') {
            steps {
                sh 'curl --fail --show-error -sS -X POST -H "Content-Type: application/json" --data-binary @test-report.json "$REPORT_URL"'
            }
        }
    }
}
