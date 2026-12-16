# Assignment Submission Portal - Jenkins CI (CSC418 Assignment 3)

Registration number: CIIT/FA23-BSE-031/ATK

A Node.js (Express) portal that accepts student name, registration number, assignment
title and submission URL. Every push is tested by a Jenkins pipeline running on a
separate agent, which archives a JSON report and sends it to a local receiver.

## Run the app
```
npm ci
npm start              # http://localhost:3000
npm run test:local     # run the tests, write test-report.json
```

## Start the report receiver (on the host, before any build)
```
npm run receiver       # 0.0.0.0:5001, saves test-report.json in the current folder
```

## Jenkins setup (PowerShell, from the project folder)
```
docker network create fa23-bse-031-jenkins-network
docker volume create fa23-bse-031-jenkins-home
docker volume create fa23-bse-031-agent-workspace
docker run -d --name fa23-bse-031-jenkins-controller --network fa23-bse-031-jenkins-network --cpus 1.5 --memory 2g -p 8080:8080 -v fa23-bse-031-jenkins-home:/var/jenkins_home jenkins/jenkins:lts-jdk21
docker build -t fa23-bse-031-agent-image -f jenkins/agent.Dockerfile jenkins
```
1. Unlock Jenkins at http://localhost:8080 and install the suggested plugins.
2. Manage Jenkins > Nodes > Built-In Node: number of executors = 0.
3. New node `fa23-bse-031-linux` (permanent): executors 1, remote root `/home/jenkins/agent`,
   label `fa23-bse-031-linux`, launch by connecting to the controller, use WebSocket.
4. Start the agent with the secret shown on the node page:
```
docker run -d --name fa23-bse-031-jenkins-agent --network fa23-bse-031-jenkins-network --cpus 1 --memory 1g -v fa23-bse-031-agent-workspace:/home/jenkins/agent -e JENKINS_URL=http://fa23-bse-031-jenkins-controller:8080 -e JENKINS_AGENT_NAME=fa23-bse-031-linux -e JENKINS_SECRET=<secret> -e JENKINS_WEB_SOCKET=true -e JENKINS_AGENT_WORKDIR=/home/jenkins/agent fa23-bse-031-agent-image
```
5. New Pipeline job `fa23-bse-031-assignment-pipeline`: Pipeline script from SCM, Git,
   this repository, branch `*/main`, script path `Jenkinsfile`. Run it once manually.
   Later pushes are detected by SCM polling.

## Pipeline stages
Checkout, Environment Check, Install Dependencies, Test, Generate Report, Archive Artifacts, Send Report.
A failed test marks the build FAILED; the report is still archived and sent.

## Passing and failing demo
```
npm run defect
git commit -am "Introduce defect"
git push
npm run fix
git commit -am "Fix defect"
git push
```
Wait for the failed build to finish before pushing the fix.

## Centralized vs distributed source control
| | Centralized (e.g. SVN) | Distributed (e.g. Git) |
|---|---|---|
| History | on one central server | every clone has the full history |
| Commit | needs the server | works offline, push later |
| Server failure | work on history stops | any clone can restore the repository |
| Branching | heavier | cheap and local |
