# LostFound — scénario de vidéo motion design

**Titre :** LostFound — retrouver un objet, sécuriser un échange

**Durée :** 2 min 30, sous la limite de 3 min du Project Book.

**Format :** 16:9, 1080p.

**Style :** motion design propre, fond clair, accents bleu/orange, captures réelles intégrées dans des cartes animées.
**Objectif :** présenter le produit, les rôles, le flux de réclamation, l’architecture et la sécurité sans montrer de secret.

## Storyboard

| Temps | Visuel | Voix off | Texte à l’écran |
|---|---|---|---|
| 0-8 s | Plan campus animé. Un étudiant laisse tomber une carte d’étudiant. Un autre la retrouve. | Sur un campus, des objets sont perdus chaque jour. Le problème n’est pas seulement de les retrouver : c’est de prouver qu’ils nous appartiennent. | LostFound |
| 8-22 s | Deux avatars pour la réclamation, puis un troisième avatar « Admin » en supervision. | La réclamation oppose le demandeur au propriétaire de l’objet. L’administrateur supervise, modère les annonces et consulte le journal ; il n’intervient qu’en cas de litige de restitution. | Claimer · Propriétaire · Admin en supervision |
| 22-38 s | Capture `Page de connexion.jpeg`, puis `Creation de compte.jpeg`, puis inscription animée. | L’utilisateur crée un compte, se connecte, et accède à une application pensée pour un usage réel. | Auth — register, login, refresh |
| 38-56 s | Capture `espace de publication.jpeg`. Un objet “Carte étudiant” se remplit : titre, catégorie, lieu, date, photo. | Publier un objet prend quelques champs : type, catégorie, lieu, date et photo. Les règles métier restent côté serveur. | Publier un objet |
| 56-74 s | Capture `detail de l'annonce.png`. Bouton “Réclamer” qui s’anime. Question secrète, boutons Accepter/Refuser puis section « Historique de suivi ». | Pour réclamer un objet, l’étudiant répond à une question de preuve. C’est le propriétaire qui accepte ou refuse, et chaque étape reste horodatée dans l’historique de la réclamation. | Claim + preuve · historique horodaté |
| 74-90 s | Captures `messagerie.jpeg` et `interieur de conversation.jpeg`. Bulles de chat animées, cadenas entre deux avatars. | La conversation reste privée entre les deux parties. Aucun contact n’est exposé publiquement. | Messages privés — deux parties seulement |
| 90-106 s | Capture `admin_vue_d'ensemble.png`, puis `activiter recente et publication.png`, puis écran « Restitutions » et onglet « Litiges ». Cartes de stats, filtres, mention « Retrouvé », journal d’activité, signalement. | La restitution est confirmée par le demandeur et le propriétaire, puis versée à un historique public anonymisé. Tout étudiant peut signaler un abus ; l’administrateur traite le litige dans sa file dédiée. | Administration — supervision + litiges |
| 106-122 s | Schéma animé : Flutter → API → MongoDB. Couches Presentation, Domain, Data qui s’empilent. | Côté client, Clean Architecture et BLoC séparent l’interface, les règles et les données. L’API Node.js applique les règles de sécurité. | Flutter BLoC · API Express · MongoDB |
| 122-136 s | Cadenas JWT, refresh rotatif, icône 403, tests verts, pipeline CI. | Argon2id, JWT court, refresh tournant, autorisation par objet, rôles, pagination et tests d’intégration sécurisent l’ensemble. | Sécurité + 25 tests API + 40 tests Flutter |
| 136-148 s | Notification push qui arrive sur un téléphone, puis ouverture directe sur l’écran de l’objet. Recherche filtrée animée. | La recherche avancée et les notifications push rendent le suivi plus rapide, sans jamais contourner le serveur. | Feature avancée — recherche + push |
| 148-158 s | Grille des 6 PR, README, `design.pdf`, `report.pdf`, tag `v1.0.0`. | Le projet est documenté, testé, découpé en pull requests et préparé comme une release. | PR #1-6 — v1.0.0 |
| 158-170 s | Logo LostFound + phrase finale + lien API/portail. | LostFound : retrouver un objet, prouver son identité, garder la confiance. | LostFound — deployed API + portail admin |

## Voix off complète

Sur un campus, des objets sont perdus chaque jour. Le problème n’est pas seulement de les retrouver : c’est de prouver qu’ils nous appartiennent.

La réclamation oppose le demandeur au propriétaire de l’objet. L’administrateur supervise, modère les annonces et consulte le journal ; il n’intervient qu’en cas de litige de restitution.

L’utilisateur crée un compte, se connecte, et accède à une application pensée pour un usage réel.

Publier un objet prend quelques champs : type, catégorie, lieu, date et photo. Les règles métier restent côté serveur.

Pour réclamer un objet, l’étudiant répond à une question de preuve. C’est le propriétaire qui accepte ou refuse, et chaque étape reste horodatée dans l’historique de la réclamation.

La conversation reste privée entre les deux parties. Aucun contact n’est exposé publiquement.

L’administrateur voit l’activité, les publications et les objets restitués. La restitution est confirmée par le demandeur et le propriétaire, puis versée à un historique public anonymisé avec la photo de l’objet. Tout étudiant peut signaler un abus ; l’administrateur traite le litige dans sa file dédiée en consultant les noms du trouveur et du réclamant.

Côté client, Clean Architecture et BLoC séparent l’interface, les règles et les données. L’API Node.js applique les règles de sécurité.

Argon2id, JWT court, refresh tournant, autorisation par objet, rôles, pagination et tests d’intégration sécurisent l’ensemble.

La recherche avancée et les notifications push rendent le suivi plus rapide, sans jamais contourner le serveur.

Le projet est documenté, testé, découpé en pull requests et préparé comme une release.

LostFound : retrouver un objet, prouver son identité, garder la confiance.

## Ce qui est réellement dans l’application

- La décision d’une réclamation est prise par le propriétaire de l’objet, vérifiée par `ItemModel.exists({ _id: claim.item, owner: ownerId })` dans `api/src/modules/claims/claim.service.ts:112`.
- L’administrateur n’accepte ni ne refuse une réclamation : les routes admin couvrent overview, activité, publications, modération, suspension et litiges de restitution dans `api/src/modules/admin/admin.routes.ts`.
- La restitution est confirmée par le demandeur et le propriétaire, puis les événements `item.returned` et `claim.returned` sont journalisés dans `api/src/modules/claims/claim.service.ts:147-229`.
- Une timeline horodatée est conservée dans chaque réclamation et affichée en lecture seule dans `app/lib/features/claims/presentation/pages/claims_page.dart`.
- Le registre public anonymisé est servi par `api/src/modules/restitutions/restitution.controller.ts` et affiché avec la photo de l’objet dans `app/lib/features/restitutions/presentation/pages/restitutions_page.dart`.
- Chaque étudiant connecté peut signaler une restitution une seule fois ; la file « Litiges » affiche les noms du trouveur et du réclamant depuis `app/lib/features/moderation/presentation/pages/admin_page.dart`.
- La conversation reste limitée aux deux parties de la réclamation dans `api/src/modules/messages/message.service.ts:10-25`.

## Conseils de montage

- Utiliser les captures réelles de `docs/screenshots/` dans des cartes avec ombre et zoom léger.
- Garder les schémas simples : 3 couches, 3 acteurs, 1 flux de réclamation.
- Ne montrer aucun token, mot de passe ou `.env`.
- Ajouter un sous-titre permanent : utile si le jury coupe le son.
- Terminer sur un plan fixe de 3 secondes avec le nom du projet et les deux liens utiles.
- La vidéo reste un backup : la démo live avec deux rôles reste prioritaire le jour de la soutenance.
