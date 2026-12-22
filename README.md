# TP 30 : Pipeline CI/CD avec Jenkins, GitHub, Docker et ngrok

## Objectif

Automatiser la compilation, les tests et le déploiement d'une application Spring Boot avec Jenkins, Docker et GitHub.

## Technologies utilisées

- Java / Spring Boot
- Maven
- Jenkins
- GitHub
- Docker
- ngrok

## Architecture du projet

<img width="304" height="443" alt="Architecture du projet" src="https://github.com/user-attachments/assets/7bdb2dc8-7709-49d1-bbec-90a43ed3d451" />

## Lancement du projet

```bash
cd POV-JAVA
mvn clean install
mvn spring-boot:run
```

## Résultats attendus

### 1. Hello from spring boot application :)

URL : http://localhost:8282/

<img width="868" height="465" alt="image" src="https://github.com/user-attachments/assets/5b183640-d895-4c1c-9d06-8b31ba285c2b" />

### 2. Users

URL : http://localhost:8282/user

<img width="828" height="364" alt="image" src="https://github.com/user-attachments/assets/0c69835f-9672-4fe8-9260-7125da5189ce" />

### 3. Presentation

URL : http://localhost:8282/presentation

<img width="660" height="496" alt="image" src="https://github.com/user-attachments/assets/06ab6bb1-9524-4516-a2ce-cdd8d7b162c7" />
