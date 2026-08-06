# 📝 Task Manager CLI — Dart

Une application CLI de gestion de tâches en **Dart pur** (sans Flutter), avec persistance JSON, héritage, génériques et tests unitaires.

---

## 🚀 Prérequis

- [Dart SDK](https://dart.dev/get-dart) `>=3.0.0`

Vérifier l'installation :
```bash
dart --version
```

---

## 📦 Installation

```bash
git clone https://github.com/Dieuleveut-Ngele/task_manager.git
cd task_manager
dart pub get
```

---

## ▶️ Lancer l'application

```bash
# Aide
dart run bin/main.dart help

# Ajouter une tâche simple
dart run bin/main.dart add "Préparer la réunion" --priority medium

# Ajouter une tâche avec date limite
dart run bin/main.dart add "Rendre le rapport" --priority high --deadline 2025-08-01

# Ajouter une tâche urgente (crée un UrgentTask)
dart run bin/main.dart add "Fix bug prod" --urgent "Le serveur est down"

# Lister toutes les tâches (triées par priorité)
dart run bin/main.dart list

# Lister triées par date limite
dart run bin/main.dart list --deadline

# Marquer une tâche comme terminée
dart run bin/main.dart done <task_id>

# Supprimer une tâche
dart run bin/main.dart delete <task_id>
```

Les données sont persistées dans `tasks.json` à la racine du projet.

---

## 🧪 Lancer les tests

```bash
dart test
```

Output attendu :
```
00:01 +12: All tests passed!
```

---

## 🏗️ Architecture

```
bin/
  main.dart                  → Point d'entrée CLI
lib/src/
  models/
    priority.dart            → enum Priority + extension (weight, fromString)
    task.dart                → abstract BaseTask, class Task, class UrgentTask
  interfaces/
    repository.dart          → abstract interface Repository<T> (générique)
  repositories/
    task_repository.dart     → TaskRepository implements Repository<Task>
  exceptions/
    task_exceptions.dart     → TaskNotFoundException, DuplicateTaskException…
  cli/
    cli_handler.dart         → Parsing des commandes et dispatch
test/
  task_manager_test.dart     → 12 tests unitaires
```

---

## ✅ Exigences techniques couvertes

| Exigence | Implémentation |
|---|---|
| Classe abstraite | `BaseTask` (abstract class) |
| Héritage | `UrgentTask extends Task` |
| Interface | `Repository<T>` (abstract interface) |
| Génériques | `Repository<T>`, `TaskRepository implements Repository<Task>` |
| Exceptions personnalisées | `TaskNotFoundException`, `DuplicateTaskException`, `StorageException`, `InvalidPriorityException` |
| Persistance JSON | `TaskRepository.load()` / `save()` via `dart:io` |
| Tests unitaires | 12 tests dans `test/task_manager_test.dart` |
