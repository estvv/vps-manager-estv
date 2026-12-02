# CI/CD

Chaque push sur `main` : GitHub se connecte au VPS avec une clé qui ne peut lancer que `deploy/deploy.sh`, qui met le clone à ce commit puis lance `update-manager.sh` : `~/Makefile` et le `Makefile` de chaque `~/projects/<projet>/` sont remplacés.

Mise en place, une fois : cloner ce dépôt dans `~/projects/vps-manager-estv` sur le VPS, pousser, puis lancer `deploy/setup.sh` depuis ton ordinateur (même assistant que les autres projets, voir leur `docs/DEPLOY.md`).

## Les modèles partagés

`templates/` contient les fichiers identiques dans chaque projet : `deploy/deploy.sh`, `deploy/setup.sh`, `deploy/restore.sh`, `.github/workflows/deploy.yml`, `docs/DEPLOY.md` et le bloc commun du `.gitignore`. Pour les changer : les modifier ici, puis

```bash
./sync-templates.sh ../notes-estv ../todo-estv …   # ou tous : ./sync-templates.sh ../*-estv ../materials-simulator-rs
```

et pousser chaque projet. Ce qui est propre à un projet est dans son `deploy/project.sh` (modèle : `templates/project.example.sh`).
