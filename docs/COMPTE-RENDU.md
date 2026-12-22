# Compte rendu du TP — Jenkins CI/CD

**Étudiante : Ilham Ayouchi**  
**Formation : Master Technologies éducatives émergentes**

## Introduction

Le travail met en place une chaîne de livraison automatisée pour le projet Spring Boot Point-of-sale du dépôt pédagogique du professeur. L'objectif est de comprendre l'intégration continue et la livraison/déploiement continu, d'automatiser la compilation et les tests avec Jenkins et Maven, puis de déployer l'application dans un conteneur Docker.

## Architecture

GitHub → webhook HTTPS → ngrok → Jenkins → Git Clone → Build Maven + JUnit → Create Docker Image → Run + test HTTP.

| Composant | Rôle |
|---|---|
| Git/GitHub | Héberger et versionner le code source |
| Jenkins | Orchestrer la chaîne automatique |
| Maven | Compiler, tester et produire le JAR |
| JUnit / MockMvc | Vérifier le contexte Spring et les trois routes |
| Docker | Empaqueter et exécuter l'application localement |
| ngrok | Fournir une URL HTTPS accessible de GitHub vers Jenkins |
| Webhook | Notifier Jenkins lors d'un push |

Le serveur Jenkins utilise le port 8080 ; l'application Spring Boot utilise le port 8282 ; le mapping Docker permet d'accéder à l'application depuis le port 8585 de la machine.

## Mise en œuvre

Le projet contient le code d'origine du professeur (commit df026bc) dans POV-JAVA et un Jenkinsfile à la racine. La commande Maven est exécutée dans ce sous-dossier. Le stage Build exécute les tests automatiquement et archive le JAR. Le Dockerfile copie ce JAR dans une image Java 17. Le stage Run supprime le conteneur test-pos précédent puis en démarre un nouveau. Enfin, un script PowerShell vérifie la disponibilité des trois routes pour éviter de déclarer un déploiement réussi si Spring Boot ne démarre pas.

Le job Jenkins peut être configuré avec le Jenkinsfile versionné ou avec la variante Pipeline script fournie. Le plugin GitHub reçoit les notifications de push ; le webhook est enregistré dans le dépôt personnel et pointe vers le tunnel ngrok.

## Résultats attendus

| Route | Résultat avant modification | Après le push de test |
|---|---|---|
| GET / | Hello from spring boot application :) | Hello from New Test :) |
| GET /user | Users | Users |
| GET /presentation | presentation | presentation |

La réussite de l'automatisation demande de constater un nouveau build déclenché par GitHub, les quatre stages réussis et la nouvelle valeur du contrôleur.

## Validation et captures à effectuer sur Windows

Ce tableau est à compléter avec les captures réellement obtenues pendant le TP ; aucune capture Jenkins/ngrok/GitHub fictive n'est fournie.

| Capture | À montrer |
|---|---|
| 1 — Dashboard | Jenkins ouvert et connecté |
| 2 — Configuration Maven | Installation nommée maven, version affichée |
| 3 — Dépôt GitHub | Code Spring Boot et Jenkinsfile déposés |
| 4 — Job | Type Pipeline, SCM et trigger |
| 5 — Premier build | Stage View et numéro du build |
| 6 — Docker | Image lachgar/pos, conteneur test-pos et port |
| 7 — Test REST | Réponse depuis localhost:8585 |
| 8 — Tunnel | ngrok actif, masquer toute donnée sensible |
| 9 — Hook | Configuration GitHub, secret masqué |
| 10 — Livraisons | Événement push avec statut HTTP 2xx |
| 11 — Nouveau build | Déclenchement automatique et quatre stages réussis |
| 12 — Test final | Nouveau texte dans le navigateur ou dans curl.exe |

Pour les tests effectivement exécutés lors de la préparation de cette archive, consulter les journaux dans le dossier preuves et le fichier BILAN-TESTS.md. Les captures de l'installation réelle doivent être réalisées sur la machine Windows de l'étudiante.

## Conclusion

Le pipeline proposé illustre l'intégration continue par la compilation et la vérification automatisées du projet et le déploiement continu local par la construction et l'exécution automatique d'une image Docker. Le webhook et ngrok permettent de relier les événements GitHub au serveur Jenkins local. La réalisation complète du TP sera confirmée après observation du déclenchement automatique et du déploiement sur la machine Windows.
