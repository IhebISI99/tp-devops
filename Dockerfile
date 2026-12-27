# Image de base : Python officiel, version légère
FROM python:3.11-slim

# Pas de fichiers .pyc ; logs affichés immédiatement ; version de l'application
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=1.0.0

# Dossier de travail dans le conteneur
WORKDIR /app

# 1) Dépendances d'abord : couche gardée en CACHE tant que requirements.txt ne change pas
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Code ensuite : le modifier ne relance pas le long pip install
COPY . .

# Sécurité : utilisateur sans privilèges, propriétaire de /app (SQLite y écrit)
RUN useradd --create-home appuser && chown -R appuser /app
USER appuser

# Documente le port écouté (c'est -p qui l'ouvre vraiment)
EXPOSE 8000

# 0.0.0.0 : indispensable pour être joignable depuis l'extérieur du conteneur
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
