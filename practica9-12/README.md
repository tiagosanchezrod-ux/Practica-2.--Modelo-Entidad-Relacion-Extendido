# Practice (Branch `practica9-12`) — EcoTrace: Electronic Waste Traceability

![PR PostgreSQL Check](https://github.com/tiagosanchezrod-ux/Practica-2.--Modelo-Entidad-Relacion-Extendido/actions/workflows/pr-postgres.yml/badge.svg?branch=practica9-12)

## Quick Start: Single-Command Non-Interactive Execution

Run the following single command from the repository root (`practica9-12` branch) to rebuild the `ecotrace_practica2` database from scratch inside the `ecotrace_pg` Docker container, apply the available SQL scripts in order, and run verification checks with zero manual interaction:

```bash
docker exec -i -e PGPASSWORD=postgres ecotrace_pg psql -U postgres -d postgres -v ON_ERROR_STOP=1 < practica9-12/script_base_completa.sql && docker exec -i -e PGPASSWORD=postgres ecotrace_pg psql -U postgres -d ecotrace_practica2 -v ON_ERROR_STOP=1 < practica9-12/ejercicio_2_2_vistas.sql && docker exec -i -e PGPASSWORD=postgres ecotrace_pg psql -U postgres -d ecotrace_practica2 -v ON_ERROR_STOP=1 -c "\dt" -c "\dv" -c "SELECT 'donantes' AS tabla, COUNT(*) AS total_renglones FROM donantes;"
```

Working repository for the delivery of **views, transactions, queries, automated tests, and continuous integration** on PostgreSQL (`ecotrace_practica2`).

## Structure of `practica9-12/`

- `script_base_completa.sql`: Idempotent creation of the base schema (`donantes`, `responsables_almacen`, `recepciones`, `recepciones_historicas`) and initial data load.
- `ejercicio_2_2_vistas.sql`: Operational and security views with permission control.
- `ejercicio_2_4_transaccion.sql`: Batch transaction (`BEGIN` / `COMMIT`) for archiving records into the historical table.
- `parte_2_vistas_y_transacciones.md`: Documentation and results for views and transactions.
- `calculo.md`: Relational calculus queries and verification.
- `portabilidad.md`: Query migration and verification on MySQL 8.0.
- `compose.yaml`: Docker Compose configuration for reproducible database deployment.
- `trabajo_individual_santiago_sanchez.md`: Individual assignment signed by Santiago Sánchez Rodríguez.

## Continuous Integration (GitHub Actions)

Every Pull Request executes `.github/workflows/pr-postgres.yml`, provisioning a PostgreSQL 16 service container, reconstructing the database from the versioned scripts, and verifying queries against the test dataset with `ON_ERROR_STOP=1`.

## Generative AI Declaration

Generative AI tools were used during this practice as technical support for drafting Markdown documentation, reviewing command syntax, and troubleshooting Git, Docker, and GitHub Actions workflows.
