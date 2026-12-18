.DEFAULT_GOAL := help

SCRIPTS_DIR := ./scripts

.PHONY: help init dev prod up down restart rebuild logs ps check migrate update backup pull-prod-db restore

help:
	@printf '%s\n' \
		'Usage: make <target>' \
		'' \
		'Cibles disponibles :' \
		'  help      Affiche cette aide' \
		'  init      Initialise le projet et matérialise l’application si APP_TEMPLATE_MATERIALIZE=1' \
		'  dev       Bascule l’environnement actif vers .env.dev' \
		'  prod      Bascule l’environnement actif vers .env.prod' \
		'  up        Démarre les services de l’environnement actif' \
		'  down      Arrête les services de l’environnement actif' \
		'  restart   Redémarre les services de l’environnement actif' \
		'  rebuild   Reconstruit les images (optionnel : make rebuild SERVICE=backend)' \
		'  logs      Affiche les logs (optionnel : make logs SERVICE=backend)' \
		'  ps        Affiche l’état des services de l’environnement actif' \
		'  check     Vérifie les invariants structurels app-template' \
		'  migrate   Applique les migrations Django dans l’environnement actif' \
		'  update    Met à jour l’application dans l’environnement actif' \
		'  backup    Crée un backup PostgreSQL dans ./backup' \
		'  pull-prod-db  Récupère la dernière sauvegarde valide de Linode (dev uniquement)' \
		'  restore   Restaure un backup PostgreSQL' \
		'' \
		'Variables utiles pour make init :' \
		'  APP_TEMPLATE_MATERIALIZE=1   Transforme une copie du template en application' \
		'  APP_TEMPLATE_DETACH_GIT=1    Réinitialise un nouveau dépôt Git après matérialisation' \
		'' \
		'Compatibilité héritée :' \
		'  DOCFORGE_INIT_APPLICATION et DOCFORGE_DETACH_GIT sont encore acceptées avec avertissement' \
		'' \
		'Options pour restore :' \
		'  make restore' \
		'            Restaure le fichier récupéré, sinon la dernière sauvegarde locale valide' \
		'  make restore FILE=./backup/__APP_SLUG___db-YYYYMMDD_HHMMSS.sql.gz' \
		'            Restaure le fichier de backup spécifié'

init:
	$(SCRIPTS_DIR)/init.sh

dev:
	$(SCRIPTS_DIR)/env-switch.sh dev

prod:
	$(SCRIPTS_DIR)/env-switch.sh prod

up:
	$(SCRIPTS_DIR)/up.sh

down:
	$(SCRIPTS_DIR)/down.sh

restart:
	$(SCRIPTS_DIR)/restart.sh

rebuild:
	$(SCRIPTS_DIR)/rebuild.sh $(SERVICE)

logs:
	$(SCRIPTS_DIR)/logs.sh $(SERVICE)

ps:
	$(SCRIPTS_DIR)/ps.sh

check:
	$(SCRIPTS_DIR)/check-invariants.sh

migrate:
	$(SCRIPTS_DIR)/migrate.sh

update:
	$(SCRIPTS_DIR)/update.sh

backup:
	$(SCRIPTS_DIR)/backup-db.sh

pull-prod-db:
	$(SCRIPTS_DIR)/backup-db.sh --pull-prod-db

restore: export PG_BACKUP_RESTORE_FILE := $(value FILE)
restore:
	@if [ -n "$$PG_BACKUP_RESTORE_FILE" ]; then \
		$(SCRIPTS_DIR)/restore-db.sh "$$PG_BACKUP_RESTORE_FILE"; \
	else \
		$(SCRIPTS_DIR)/restore-db.sh; \
	fi
