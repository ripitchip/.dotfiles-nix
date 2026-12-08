# Prompt snippets (extension pi)

Extension locale `pi` : des règles de prompt courtes et indépendantes,
activables à la demande pour un message donné. Contrairement aux skills, un
snippet n'est pas chargé automatiquement — il est collé avant ou après ton
message au moment de l'envoi, puis désactivé.

Liée dans `~/.pi/agent/extensions/prompt-snippets` par
`modules/home/pi.nix` (`home.file`). Les snippets sont donc lus dans le
`/nix/store` : modifier un snippet ou en ajouter un demande un
`nixos-rebuild switch` (ou `home-manager switch`) — ce n'est pas éditable à
chaud.

## Utilisation

- `alt+s` ou `/snippets` : ouvre le menu (espace = activer/désactiver,
  `tab` = aperçu, `entrée` = valider, `esc` = annuler).
- Les snippets actifs apparaissent dans un widget au-dessus de l'éditeur
  (`↑ prepend` en couleur d'accent, `↓ append` en couleur d'avertissement).
- À l'envoi : groupe prepend (trié par `order`), puis ton texte, puis groupe
  append (trié par `order`), séparés par une ligne vide.
- Les bascules sont remises à zéro après chaque envoi et au démarrage de
  session.

## Ajouter un snippet

Un fichier markdown dans `snippets/`, avec frontmatter :

```markdown
---
name: Concise
description: Keep answers short and to the point
placement: prepend
order: 10
---
Keep your response concise. Skip preamble and unnecessary explanation.
```

| Champ         | Requis | Notes                                                                          |
| ------------- | ------ | ------------------------------------------------------------------------------ |
| `name`        | non    | Nom affiché ; par défaut le nom de fichier sans `.md`                          |
| `description` | non    | Affichée à droite du nom dans le menu                                          |
| `placement`   | non    | `prepend` ou `append` (défaut : `append`)                                      |
| `order`       | non    | Tri dans le groupe et dans le texte appliqué (défaut : `9999`, puis par `name`) |

Le menu et l'envoi relisent le dossier `snippets/` à chaque fois (pas besoin
de `/reload` pour un fichier déjà présent dans le store).
