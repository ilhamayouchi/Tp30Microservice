# TP — CI/CD avec Jenkins, Maven, Spring Boot et Docker

**Étudiante : Ilham Ayouchi**  
**Formation : Master Technologies éducatives émergentes**

Ce dossier part du projet pédagogique du professeur : [lachgar/jenkins](https://github.com/lachgar/jenkins), branche `main`, commit `df026bc5822baf70fa261e28164826c6a9ef2f26`. Les trois routes REST d'origine sont conservées. Les ajouts concernent principalement le pipeline, les tests, la documentation et les réglages de Docker.

## 1. Architecture

```mermaid
flowchart LR
  A[Commit et push GitHub] --> B[Webhook HTTPS]
  B --> C[ngrok]
  C --> D[Jenkins localhost:8080]
  D --> E[Git Clone]
  E --> F[Build Maven + JUnit]
  F --> G[Create Docker Image]
  G --> H[Run conteneur + test HTTP]
  H --> I[Application localhost:8585]
```

- **CI** : récupérer, compiler, tester et empaqueter le code à chaque changement.
- **CD** : automatiser la livraison ; dans ce TP, le déploiement se termine par l'exécution d'un conteneur local.
- La branche utilisée est `main`. Aucune image n'est poussée vers Docker Hub.
- Spring Boot écoute sur **8282** dans le conteneur ; le navigateur Windows utilise **8585**. Jenkins écoute sur **8080**.

## 2. Contenu

```text
TP-Jenkins-CICD/
├── Jenkinsfile                    # Pipeline as code (recommandé)
├── README.md                      # Guide complet
├── .gitignore
├── POV-JAVA/
│   ├── pom.xml
│   ├── mvnw.cmd / mvnw
│   ├── .mvn/wrapper/maven-wrapper.properties
│   ├── Dockerfile
│   ├── .dockerignore
│   └── src/
│       ├── main/                  # Application d'origine et configuration
│       └── test/                  # Test contexte + trois routes HTTP
├── scripts/
│   └── smoke-test.ps1             # Attente du conteneur + vérifications HTTP
└── docs/
    ├── Jenkinsfile-inline.txt     # Variante à coller dans Jenkins (Tâche 8)
    ├── COMPTE-RENDU.md            # Explications et bilan
    └── preuves/                   # Résultats réellement obtenus
```

## Partie A — Jenkins sur Windows (tâches 1–2)

Avant installation, ouvrir PowerShell ou CMD :

```powershell
java -version
javac -version
git --version
docker version
```

Installer un **JDK 21** (Jenkins LTS récent exige Java 21 ou 25 ; le projet Spring Boot est compilé pour Java 17). Démarrer Docker Desktop en mode conteneurs Linux. Les commandes `docker version` doivent afficher aussi la section Server.

1. Télécharger Jenkins LTS MSI depuis https://www.jenkins.io/download/.
2. Suivre l'installation Windows. Choisir le dossier du JDK 21, et le port 8080 (ou 8090 si déjà occupé).
3. Privilégier un compte Windows non administrateur dédié doté du droit de se connecter en tant que service. Vérifier que ce compte peut utiliser Git, Java et Docker Desktop. Ne pas donner des droits administrateur uniquement pour contourner un problème.
4. Ouvrir http://localhost:8080/ et lire le chemin du fichier `initialAdminPassword` affiché sur la page. Copier son contenu depuis ce fichier sur le PC, sans le publier.
5. Installer les plugins recommandés et créer l'utilisateur administrateur personnel. Ne pas désactiver la sécurité.
6. Vérifier le Dashboard. Dans Manage Jenkins → Plugins, vérifier l'installation de **Pipeline**, **Git**, **GitHub** (plugin nécessaire au trigger et au webhook), **JUnit**, **Timestamper** et **Pipeline: Stage View** (si désiré pour l'affichage). Si demandé par le professeur, installer également GitHub Integration ; ce dernier ne remplace pas GitHub.

**Alternative locale** si le service Windows et Docker Desktop ne communiquent pas : arrêter le service Jenkins (pour éviter un conflit), télécharger le fichier WAR LTS officiel et lancer `java -jar jenkins.war --httpPort=8080` depuis la session Windows qui utilise Docker. Ce processus doit rester ouvert. Selon JENKINS_HOME, l'initialisation peut être à refaire. Ne pas désactiver les contrôles d'accès Docker.

## Partie B — Maven (tâches 3–4)

1. Dashboard → Manage Jenkins → Tools.
2. Maven installations → Add Maven.
3. Name : **maven** (orthographe exacte).
4. Cocher Install automatically, sélectionner **3.9.6** ou une 3.9.x compatible.
5. Save. Si le téléchargement automatique échoue, renseigner le répertoire d'une installation locale Maven et décocher l'installation automatique.

Le bloc `tools { maven 'maven' }` utilise ce nom, pas le nom de la version.

## Partie C — Projet Maven et GitHub (tâches 5–6)

Décompresser le ZIP. Dans le dossier du projet :

```powershell
cd POV-JAVA
mvn -version
mvn clean install
java -jar target/Point-of-sale-0.0.1-SNAPSHOT.jar
```

Si Maven n'est pas installé sur Windows, le wrapper fourni permet aussi d'exécuter `.\mvnw.cmd clean install`. Il télécharge Maven si nécessaire. Le Jenkinsfile utilise l'outil Maven configuré dans Jenkins. Le dossier target et le JAR seront générés par Maven ; ils ne sont pas inclus dans le ZIP.

Dans un deuxième terminal :

```powershell
curl.exe http://localhost:8282/
curl.exe http://localhost:8282/user
curl.exe http://localhost:8282/presentation
```

Résultats attendus :

| Route | Corps |
|---|---|
| / | Hello from spring boot application :) |
| /user | Users |
| /presentation | presentation |

Arrêter le processus Java local avec Ctrl+C après le test.

### Publier le dossier dans GitHub

1. Créer un dépôt **vide** (sans README, licence ni .gitignore générés) nommé `first_test_jenkis` dans ton compte ou choisir un autre nom. Le nom proposé ci-dessous n'est qu'un exemple ; il n'est pas créé automatiquement.
2. Revenir à la racine `TP-Jenkins-CICD` (celle contenant le Jenkinsfile).

```powershell
git init -b main
git add .
git commit -m "TP Jenkins CI CD Spring Boot Docker"
git remote add origin https://github.com/ilhamayouchi/first_test_jenkis.git
git push -u origin main
```

Adapter l'URL si le nom du dépôt diffère. S'authentifier avec Git Credential Manager ou une méthode GitHub autorisée, sans enregistrer de secret dans le projet. Si le dépôt distant contient déjà du travail, intégrer ses commits avant de pousser : ne pas faire de force-push. Avec un dépôt privé, configurer une credential Jenkins appropriée pour accéder au SCM.

## Partie D — Créer le Pipeline (tâches 7–8)

### Option 1 : Jenkinsfile versionné (recommandée)

1. Dashboard → New Item → nom **my-project** → Pipeline → OK.
2. Description : CI/CD Spring Boot + Docker.
3. GitHub project : URL du dépôt personnel (sans obligation de suffixe .git).
4. Build Triggers : cocher **GitHub hook trigger for GITScm polling** si affiché (le Jenkinsfile déclare aussi `githubPush()`).
5. Pipeline → Definition : **Pipeline script from SCM**.
6. SCM : Git ; Repository URL : URL HTTPS de ton dépôt ; Credentials : None pour dépôt public.
7. Branch Specifier : `*/main`.
8. Script Path : `Jenkinsfile`.
9. Save, puis effectuer un premier Build Now.

L'avantage : le fichier de pipeline est versionné avec le projet, il n'y a pas d'URL de dépôt codée en dur et `checkout scm` récupère la révision correcte.

### Option 2 : respecter exactement le mode « Pipeline script » du sujet

Dans la section Pipeline, choisir **Pipeline script** (pas SCM), puis copier **tout** le contenu de `docs/Jenkinsfile-inline.txt`. Remplacer l'URL GitHub et la branche si nécessaire. Save, Build Now. Ne pas utiliser les deux options dans le même job.

### Les quatre stages

| Stage | Action | Résultat |
|---|---|---|
| Git Clone | `checkout scm` (ou `git` dans la variante inline) | Code du dépôt personnel dans le workspace |
| Build | `dir('POV-JAVA')` puis `mvn -B clean install` | Compilation, exécution de JUnit, jar et rapports |
| Create Docker Image | `docker build -t lachgar/pos:latest .` dans POV-JAVA | Image Docker locale |
| Run | Supprime l'ancien test-pos s'il existe, lance le nouveau puis teste les routes | Conteneur et vérification HTTP |

Le script utilise `bat` (Windows). `dir('POV-JAVA')` est indispensable pour localiser le pom.xml et le Dockerfile. Les builds concurrents du même job sont interdits pour éviter que deux builds ne manipulent le même conteneur simultanément.

## Partie E — Build manuel (tâche 9)

Cliquer Build Now, puis sur le numéro du build → Console Output. Une fois terminé, vérifier la Stage View et les tests JUnit. L'artefact JAR est conservé dans Jenkins. Les quatre étapes doivent être vertes ; le succès n'est acquis que si les tests HTTP du conteneur passent.

Contrôler depuis PowerShell :

```powershell
docker images lachgar/pos
docker ps --filter "name=test-pos"
docker logs --tail 80 test-pos
curl.exe http://localhost:8585/
curl.exe http://localhost:8585/user
curl.exe http://localhost:8585/presentation
```

Le mapping (plus prudent pour le TP local) est `127.0.0.1:8585:8282` : le service Spring n'est pas exposé sur toutes les interfaces réseau. Le test HTTP attend le démarrage de Spring Boot. Il accepte toute réponse à / commençant par `Hello from` pour permettre la modification de texte demandée dans le test webhook.

**Test Docker manuel facultatif**, depuis la racine :

```powershell
cd POV-JAVA
mvn clean install
docker build -t lachgar/pos:latest .
docker run --name test-pos -d -p 127.0.0.1:8585:8282 lachgar/pos:latest
cd ..
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\smoke-test.ps1
```

Avant de refaire ce test, si le conteneur du TP existe déjà : `docker rm -f test-pos`. Ne supprimer aucun conteneur qui ne t'appartient pas. Le pipeline le fait automatiquement pour ce nom uniquement.

## Partie F — ngrok et webhook (tâches 10–18)

### 10–13 : installer et démarrer ngrok

1. Télécharger ngrok pour Windows depuis https://ngrok.com/download/windows.
2. En installation manuelle, placer ngrok.exe dans C:\ngrok et ajouter ce dossier au PATH (ouvrir un nouveau terminal). Une installation via Microsoft Store est également possible.
3. Créer/se connecter à son compte ngrok, puis copier sa commande personnelle d'ajout de l'authtoken. Les chevrons ci-dessous sont un espace réservé : ne pas prendre ce texte littéralement.

```powershell
ngrok version
ngrok config add-authtoken "TON_AUTHTOKEN"
ngrok http 8080
```

Si Jenkins est sur 8090, utiliser `ngrok http 8090`. Copier l'adresse publique HTTPS affichée dans le tunnel. Garder ngrok ouvert pendant le test.

**Sécurité** : le tunnel rend Jenkins joignable publiquement. Utiliser la version LTS à jour, exiger une connexion, interdire l'accès anonyme aux builds et à l'administration. Ne jamais publier mot de passe, token ngrok, secrets ou captures non masquées. Le secret du webhook est distinct du token ngrok. En production, limiter l'exposition aux seules routes et sources nécessaires via un proxy ou une politique d'accès adaptée. Le tunnel ne sert que pendant l'exercice.

### 14–16 : enregistrer le webhook GitHub et la configuration Jenkins

Configurer d'abord un secret partagé aléatoire dans Jenkins : Manage Jenkins → Credentials → System → Global credentials → Add Credentials → Secret text, puis Manage Jenkins → System → GitHub → Advanced → Shared secrets → Add shared secret (le libellé peut varier selon le plugin). Sélectionner le secret créé et sauvegarder. Saisir exactement le même secret dans GitHub, sans l'écrire dans le dépôt.

Dans le dépôt personnel GitHub : Settings → Webhooks → Add webhook.

| Champ | Valeur |
|---|---|
| Payload URL | `https://TON-DOMAINE-NGROK/github-webhook/` |
| Content type | `application/json` |
| Secret | la même valeur secrète configurée dans Jenkins |
| SSL verification | Enable SSL verification |
| Events | Just the push event |
| Active | coché |

Enregistrer. Conserver le slash final de /github-webhook/. Dans Jenkins → Manage Jenkins → System, le champ **Jenkins URL** se trouve dans Jenkins Location ; pour ce test, si une URL publiée est nécessaire, utiliser l'adresse HTTPS du tunnel sans suffixe webhook, puis revenir à localhost après l'exercice. Le champ Published Jenkins URL de GitHub Integration peut exister selon la version ; il n'est pas requis pour un webhook ajouté manuellement.

Le plugin **GitHub** doit être installé et le trigger activé. Effectuer un Build Now avant le premier push de test pour initialiser le pipeline et associer son dépôt. Si l'URL ngrok change, mettre à jour l'URL du webhook.

### 17–18 : vérifier le déclenchement automatique

Ouvrir `POV-JAVA/src/main/java/com/example/Point/of/sale/controller/HelloController.java`.

Modifier :

```java
return "Hello from spring boot application :)";
```

en :

```java
return "Hello from New Test :)";
```

Puis, depuis la racine :

```powershell
git add POV-JAVA/src/main/java/com/example/Point/of/sale/controller/HelloController.java
git commit -m "Test webhook Jenkins automatique"
git push
```

1. GitHub → Settings → Webhooks → sélectionner le hook → Recent Deliveries. Un événement push devrait présenter un statut HTTP **2xx** (un 3xx indique une redirection à vérifier, pas une preuve de succès).
2. Jenkins → job my-project : vérifier que le numéro a augmenté sans Build Now et que le motif du build indique le changement GitHub.
3. Console Output : vérifier les quatre stages et la réussite du test HTTP.
4. `curl.exe http://localhost:8585/` doit afficher le nouveau texte.
5. Facultatif : ouvrir http://localhost:4040/ pour inspecter le tunnel ngrok, sans diffuser de données sensibles.

Un HTTP 2xx du webhook ne prouve pas à lui seul que le pipeline s'est exécuté : vérifier le build et la nouvelle réponse REST.

## Dépannage rapide

| Problème | Que faire |
|---|---|
| Port 8080 occupé | `netstat -ano \| findstr :8080` ; choisir un autre port Jenkins et adapter ngrok. Ne pas arrêter à l'aveugle un service. |
| Maven introuvable | Vérifier Tools → Maven → name maven et l'installation. |
| No POM in this directory | Exécuter Maven dans POV-JAVA. |
| Release version 17 not supported | Vérifier JDK complet (javac) et JAVA_HOME ; utiliser JDK 21. |
| Docker daemon inaccessible | Démarrer Docker Desktop ; vérifier `docker version` dans le même compte que le service Jenkins. |
| Port 8585 occupé | Identifier son propriétaire ; libérer le port si autorisé ou adapter HOST_PORT. |
| test-pos already in use | Si c'est bien celui du TP, le pipeline le supprime avant de lancer le nouveau. |
| Docker COPY target/... not found | Construire le JAR avant Docker, depuis POV-JAVA. |
| Webhook 404 / 403 | Vérifier URL et slash final, plugin GitHub, secret et tunnel. |
| Webhook 2xx mais pas de build | Vérifier branche main, URL Git personnelle, trigger, premier build et dernier commit. |
| HTTP 8585 ne répond pas | Consulter docker ps -a et docker logs test-pos. |

## Captures réelles à insérer dans le compte rendu

Les captures de ton installation Windows et de tes comptes ne peuvent pas être générées à partir du code. Une liste de contrôle se trouve dans `docs/COMPTE-RENDU.md`. Les fichiers dans `docs/preuves` contiennent uniquement les vérifications effectuées dans l'environnement de préparation de cette archive. Voir notamment `docs/preuves/BILAN-TESTS.md`. Pour conserver le code pédagogique, Spring Boot 3.2.1 est inchangé ; il doit être mis à jour avant un usage de production.

Pour terminer le TP, arrêter ngrok (Ctrl+C), désactiver le webhook temporaire ou le supprimer si tu ne réutilises pas le tunnel, puis retirer le conteneur du TP si souhaité :

```powershell
docker rm -f test-pos
```

## Références officielles

- Projet du professeur : https://github.com/lachgar/jenkins
- Installation Jenkins Windows : https://www.jenkins.io/doc/book/installing/windows/
- Compatibilité Java/Jenkins : https://www.jenkins.io/doc/book/platform-information/support-policy-java/
- Pipeline as code : https://www.jenkins.io/doc/book/pipeline/getting-started/
- Plugin GitHub : https://plugins.jenkins.io/github/
- ngrok : https://ngrok.com/docs/share-localhost/webhooks
- Contrôle des webhooks : https://docs.github.com/en/webhooks/using-webhooks/validating-webhook-deliveries
- Livraisons GitHub : https://docs.github.com/en/webhooks/testing-and-troubleshooting-webhooks/viewing-webhook-deliveries
