# Bilan des tests réellement exécutés

**Date : 21 décembre 2026 (UTC)**  
**Environnement de préparation : Linux, JDK OpenJDK 21.0.13.1, Maven 3.9.6.**  
**Projet :** dépôt pédagogique lachgar/jenkins, commit df026bc5822baf70fa261e28164826c6a9ef2f26, avec les ajouts du TP.

| Vérification | Résultat constaté |
|---|---|
| Récupération du dépôt GitHub du professeur | Réussie |
| `mvn -B clean install` | BUILD SUCCESS |
| Test de chargement du contexte Spring | 1 réussi |
| Tests MockMvc des trois routes | 3 réussis |
| Total JUnit | 4 tests, 0 échec, 0 erreur, 0 ignoré |
| Construction Maven du JAR | Point-of-sale-0.0.1-SNAPSHOT.jar (environ 44 Mio) |
| Démarrage réel du JAR | Tomcat démarré sur le port 8282 |
| GET / | HTTP 200 — Hello from spring boot application :) |
| GET /user | HTTP 200 — Users |
| GET /presentation | HTTP 200 — presentation |
| Image Docker et conteneur | Non exécutés : moteur Docker indisponible dans cet environnement |
| Pipeline Jenkins sous Windows | Écrit et vérifié statiquement ; exécution à effectuer sur le PC |
| Tunnel ngrok, webhook et push personnel | À configurer et valider sur le PC et le compte GitHub personnel |

## Journaux joints

- `maven-build.log` : sortie réelle du dernier build Maven réussi.
- `com.example.Point.of.sale.PointOfSaleApplicationTests.txt` : résultat du test d'origine.
- `com.example.Point.of.sale.HelloControllerTests.txt` : résultat des trois tests ajoutés.
- `spring-boot-demarrage.log` : démarrage réel du JAR.
- `test-http-local.txt` : réponses HTTP réellement reçues hors Docker.

Un premier essai a montré l'absence du compilateur JDK dans l'environnement Linux puis une restriction de l'attachement dynamique de Mockito. Le JDK complet a été installé temporairement pour les vérifications et le fichier de configuration **src/test/resources/mockito-extensions/org.mockito.plugins.MockMaker** utilise le moteur subclass (inutile d'instrumenter les classes finales pour ces tests). Le build final et toutes les assertions sont passés, sans ignorer les tests.

Le répertoire Maven target n'est pas inclus dans le ZIP : il est régénéré par Maven lors du build. Le projet Spring Boot d'origine (3.2.1) a été conservé pour respecter le TP ; cette version ancienne est destinée à la démonstration locale et doit être mise à jour avant un usage de production.

Les résultats Jenkins, Docker, ngrok et GitHub personnels ne sont pas présentés comme réalisés : ils dépendent de l'installation Windows, de Docker Desktop, du dépôt personnel et des identifiants de l'étudiante.
