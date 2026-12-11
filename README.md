# Práctica (Rama `practica9-12`) – EcoTrace: Trazabilidad de Residuos Electrónicos

![PR PostgreSQL Check](https://github.com/tiagosanchezrod-ux/Practica-2.--Modelo-Entidad-Relacion-Extendido/actions/workflows/pr-postgres.yml/badge.svg?branch=practica9-12)

Repositorio de trabajo para la entrega de **vistas, transacciones, consultas, pruebas automatizadas e integración continua** sobre PostgreSQL (`ecotrace_practica2`).

## Estructura de `practica9-12/`

- `script_base_completa.sql`: Creación idempotente del esquema base (`donantes`, `responsables_almacen`, `recepciones`, `recepciones_historicas`) y carga inicial de datos.
- `ejercicio_2_2_vistas.sql`: Vistas operativas y de seguridad con control de permisos.
- `ejercicio_2_4_transaccion.sql`: Transacción en lote (`BEGIN` / `COMMIT`) para archivado en tabla histórica.
- `parte_2_vistas_y_transacciones.md`: Documentación y resultados de vistas y transacciones.
- `portabilidad.md`: Migración y verificación de consultas en MySQL 8.0.
- `trabajo_individual_santiago_sanchez.md`: Trabajo individual firmado por Santiago Sánchez Rodríguez.

## Integración continua (GitHub Actions)

Cada Pull Request ejecuta `.github/workflows/pr-postgres.yml`, levantando un servicio de PostgreSQL 16, reconstruyendo la base desde los scripts versionados y verificando consultas sobre los datos de prueba.