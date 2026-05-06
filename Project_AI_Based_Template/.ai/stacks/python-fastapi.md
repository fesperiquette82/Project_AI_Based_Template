# Stack — Python + FastAPI

> Profil stack charge quand `"python-fastapi"` est present dans `.ai/project-profile.json > stacks`.

## Outillage de reference

| Domaine | Outil |
|---|---|
| Langage | Python >= 3.11 |
| Framework | FastAPI |
| Serveur ASGI | uvicorn (dev), gunicorn+uvicorn (prod) |
| Validation | Pydantic v2 |
| Tests | pytest + pytest-asyncio |
| Client test HTTP | `httpx.AsyncClient` (PAS `TestClient` pour l'async) |
| Lint | ruff |
| Format | ruff format (ou black) |
| Type-check | mypy (strict) ou pyright |
| Env virtuel | venv (ou uv, poetry) |

## Repertoire cible

Par defaut : `backendDir` du `project-profile.json` (ex. `backend/`).
Toutes les commandes ci-dessous sont lancees depuis ce repertoire.

## Commandes standard

```bash
cd $BACKEND_DIR
python -m venv .venv
source .venv/bin/activate          # Linux/macOS
# .venv\Scripts\activate            # Windows
pip install -r requirements.txt -r requirements-dev.txt

ruff check .
ruff format --check .
mypy .
pytest --cov=. --cov-report=term-missing
uvicorn main:app --reload
```

## Conventions de nommage des tests

- Repertoire `tests/` a la racine du backend, miroir de la structure.
- Pattern `test_*.py` (convention pytest).
- Fixtures partagees dans `tests/conftest.py`.

## Regles specifiques a la stack

### 1. Tests async = `httpx.AsyncClient` + `pytest-asyncio`
- Interdit : utiliser `TestClient` de FastAPI pour tester du code async (limitations connues).
- Pattern :
  ```python
  import pytest
  from httpx import AsyncClient, ASGITransport
  from main import app

  @pytest.mark.asyncio
  async def test_read_root():
      async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as client:
          r = await client.get("/")
          assert r.status_code == 200
  ```

### 2. Pydantic v2
- Tous les schemas I/O passent par Pydantic.
- Pas de `dict` non type dans les signatures publiques.
- `model_config = ConfigDict(extra="forbid")` pour rejeter les champs inconnus en entree.

### 3. Dependency Injection via `Depends`
- Les dependances (DB, services externes) sont injectees via `Depends()`.
- Permet de surcharger en test avec `app.dependency_overrides`.
- Interdit : appels directs a la DB dans les route handlers.

### 4. Type hints obligatoires
- Toutes les fonctions publiques ont des types sur parametres et retour.
- `mypy --strict` passe sur le backend.

### 5. Gestion d'erreur
- `HTTPException` pour les erreurs HTTP attendues.
- Middleware d'erreur pour capter et logger les exceptions non attendues.
- Pas de `except:` nu -> toujours typer l'exception.

### 6. Migrations DB
- Alembic (ou equivalent). Jamais de `Base.metadata.create_all()` en production.
- Les migrations sont versionnees.

## Patterns recommandes

- Couches : `routers/` -> `services/` -> `repositories/` -> DB.
- Services pures testables sans monter FastAPI.
- Configuration via Pydantic Settings (`BaseSettings`).
- Logs structures (JSON) en production.

## Anti-patterns a rejeter

- Logique metier dans les route handlers.
- `TestClient` pour tester du async (utiliser `AsyncClient`).
- `print()` pour logger.
- Mocks de Pydantic -> si besoin de mocker, probleme d'architecture.
- Variables globales pour l'etat applicatif (DB session, cache...) — passer par DI.
- `sys.path` manipule pour imports -> structurer en package.

## Checklist pre-commit (Python FastAPI)

- [ ] `ruff check .` passe
- [ ] `ruff format --check .` passe
- [ ] `mypy .` passe (ou pyright)
- [ ] `pytest` passe
- [ ] Couverture >= seuil du projet
- [ ] Pas de `TestClient` ajoute pour du code async
- [ ] Types sur toutes les nouvelles fonctions publiques
- [ ] Migrations Alembic creees si le schema DB change

## Validator associe

`scripts/lib/validate-python-fastapi.sh` — ruff + mypy + pytest dans `$BACKEND_DIR`.
