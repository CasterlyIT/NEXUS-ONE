.PHONY: up migrate seed seed-atlas seed-demo reset-admin create-pulse-sync-user backfill-grn-po-numbering test logs shell down

up:
	docker compose up -d --build

migrate:
	docker compose exec api alembic upgrade head

seed:
	docker compose exec api python scripts/seed.py

seed-atlas:
	docker compose exec api python scripts/seed_atlas.py

seed-demo:
	docker compose exec api python scripts/seed_demo_data.py

reset-admin:
	docker compose exec api python scripts/reset_admin_password.py

create-pulse-sync-user:
	docker compose exec api python scripts/create_pulse_sync_service_user.py

backfill-grn-po-numbering:
	docker compose exec api python scripts/backfill_grn_po_numbering.py

test:
	docker compose exec api pytest -q

logs:
	docker compose logs -f api

shell:
	docker compose exec api /bin/bash

down:
	docker compose down
