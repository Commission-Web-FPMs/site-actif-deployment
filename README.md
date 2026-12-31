# actif · déploiement

Helm est réconcilié par Argo CD. Les ressources d’isolation, le stockage,
l’identité et les secrets sont gérés par Commission-Web-FPMs/k8s-cluster.
La branche develop cible DEV et main cible la recette avant bascule.
Le second dépôt source de l’application Argo CD fournit image.yaml sur
la branche images-develop ou images-main après une construction réussie.
Le tag doit être le SHA Git complet du code. Le backend et le frontend
sont promus ensemble. Pour revenir en arrière, rétablir le dernier fichier
image.yaml compatible avec le schéma par un nouveau commit, sans réécriture.

Le mode de validation interdit les effets externes. Le domaine historique
n’est jamais configuré par ce chart. MAIN exige aussi le contrôle d’accès
de recette. Les volumes persistants ne sont pas supprimés par ce chart.

Pour contrôler un rendu local, récupérer image.yaml de la branche images-develop.
Les deux empreintes SHA-256 sont obligatoires.

```sh
helm template site-actif-dev . -n site-actif-dev -f image.yaml --set hostname=actif-dev.web.magellan.fpms.ac.be
```

Les hôtes temporaires affichent l'état courant des postes en lecture seule
depuis le domaine historique. Ce relais est limité à la phase de migration.
En MAIN uniquement, définir reviewDatabase avec le nom de la copie contrôlée
après restauration et vérification des droits en lecture seule. Cette option
désactive le peuplement initial. La sonde de disponibilité vérifie les tables
avant la mise en service. Ne pas basculer le domaine avant le retrait du
relais et la validation de la collecte définitive.

## Disponibilité de la partie statique

Deux réplicas d’une version du frontend occupent des nœuds distincts.
Le changement d’image conserve les réplicas prêts jusqu’à la disponibilité
des nouveaux. Le placement évite les nœuds Authentik et le primaire
PostgreSQL quand la capacité le permet. Contrôler les nœuds et les EndpointSlices après chaque livraison.
L’API conserve un seul réplica. Une réponse de la page HTML ne suffit pas
pour établir la disponibilité du service. Vérifier également l’API,
l’accès à la base et la redirection de connexion.
