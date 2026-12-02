import os
import subprocess
import sys

PG_CONTAINER = os.getenv("PG_CONTAINER", "ecotrace_pg")
PG_HOST = os.getenv("PG_HOST", "host.docker.internal")
PG_PORT = os.getenv("PG_PORT", "5432")
PG_USER = os.getenv("PG_USER", "postgres")
PG_DB = os.getenv("PG_DB", "postgres")
PG_PASSWORD = os.getenv("PG_PASSWORD", "")
MAX_ROWS = int(os.getenv("MAX_ROWS", "20"))
OUT_FILE = os.path.join("practica6-8", "relax", "grupo_ewaste.txt")

if not (10 <= MAX_ROWS <= 30):
    print("MAX_ROWS debe estar entre 10 y 30", file=sys.stderr)
    sys.exit(1)

def run_sql_rows(sql):
    cmd = ["docker", "exec", "-i", "-e", "PGCLIENTENCODING=UTF8"]
    if PG_PASSWORD:
        cmd.extend(["-e", f"PGPASSWORD={PG_PASSWORD}"])
    cmd.extend([
        PG_CONTAINER,
        "psql",
        "-h", PG_HOST,
        "-p", PG_PORT,
        "-U", PG_USER,
        "-d", PG_DB,
        "-t", "-A", "-F", "\t",
        "-c", sql
    ])
    res = subprocess.run(cmd, capture_output=True)
    if res.returncode != 0:
        print(res.stderr.decode("utf-8", errors="replace"), file=sys.stderr)
        sys.exit(res.returncode)
    stdout_text = res.stdout.decode("utf-8", errors="replace")
    lines = [line.strip("\r") for line in stdout_text.splitlines() if line.strip()]
    return [line.split("\t") for line in lines]

def run_sql_cols(table):
    sql = f"""
    SELECT column_name
    FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = '{table}'
    ORDER BY ordinal_position;
    """
    return [r[0] for r in run_sql_rows(sql)]

def fmt_val(val):
    if val is None or val == "":
        return "null"
    try:
        int(val)
        return val
    except ValueError:
        pass
    try:
        float(val)
        return val
    except ValueError:
        pass
    escaped = val.replace("'", "''")
    return f"'{escaped}'"

donantes_rows = run_sql_rows(f"SELECT * FROM donantes ORDER BY id_donante LIMIT {MAX_ROWS};")
resp_rows = run_sql_rows(f"SELECT * FROM responsables_almacen ORDER BY id_responsable LIMIT {MAX_ROWS};")

valid_donantes = {r[0] for r in donantes_rows}
valid_resp = {r[0] for r in resp_rows}

all_rec_rows = run_sql_rows("SELECT * FROM recepciones ORDER BY id_recepcion;")
rec_cols = run_sql_cols("recepciones")
idx_don = rec_cols.index("id_donante")
idx_resp = rec_cols.index("id_responsable")

rec_rows = [
    r for r in all_rec_rows
    if r[idx_don] in valid_donantes and r[idx_resp] in valid_resp
][:MAX_ROWS]

tables_data = [
    ("donantes", run_sql_cols("donantes"), donantes_rows),
    ("responsables_almacen", run_sql_cols("responsables_almacen"), resp_rows),
    ("recepciones", rec_cols, rec_rows),
]

for name, _, rows in tables_data:
    if not (10 <= len(rows) <= 30):
        print(f"Aviso: '{name}' tiene {len(rows)} filas (se requieren entre 10 y 30).", file=sys.stderr)

blocks = []
for rel_name, cols, rows in tables_data:
    header = f"{rel_name} = {{\n  {', '.join(cols)}"
    tuple_lines = [f"  {', '.join(fmt_val(v) for v in r)}" for r in rows]
    body = "\n".join(tuple_lines)
    blocks.append(f"{header}\n{body}\n}}")

os.makedirs(os.path.dirname(OUT_FILE), exist_ok=True)
with open(OUT_FILE, "w", encoding="utf-8") as f:
    f.write("group: E-waste Normalizado\n\n" + "\n\n".join(blocks) + "\n")

print(f"Generado {OUT_FILE} con {len(donantes_rows)} donantes, {len(resp_rows)} responsables y {len(rec_rows)} recepciones.")
