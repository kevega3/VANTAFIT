# 🗄️ Crear y Inicializar la Base de Datos VantaFit

## Paso 1: Obtener tus credenciales de Neon

Tu `.env.local` ya tiene la conexión:
```env
DATABASE_URL=postgresql://neondb_owner:npg_MGB5mnPh9fOr@ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech/neondb?sslmode=require
```

Extrae:
- **Host**: `ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech`
- **Usuario**: `neondb_owner`
- **Contraseña**: `npg_MGB5mnPh9fOr`
- **BD**: `neondb`
- **Puerto**: `5432` (por defecto)

## Paso 2: Ejecutar el Script SQL

### Opción A: Usando psql (si tienes PostgreSQL instalado localmente)

```bash
# Descarga el script desde public/SETUP_VANTAFIT.sql
psql -h ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech \
     -U neondb_owner \
     -d neondb \
     -f public/SETUP_VANTAFIT.sql
```

Luego ingresa la contraseña: `npg_MGB5mnPh9fOr`

### Opción B: Usando Neon Web Console

1. Abre https://console.neon.tech
2. Ve a tu proyecto VantaFit
3. Click en "SQL Editor"
4. Copia el contenido completo de `public/SETUP_VANTAFIT.sql`
5. Pégalo en el editor
6. Click "Run"

### Opción C: Desde PowerShell (Windows)

```powershell
# Instala pgcli (Python client)
pip install pgcli

# Conecta y ejecuta
pgcli postgresql://neondb_owner:npg_MGB5mnPh9fOr@ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech/neondb < public/SETUP_VANTAFIT.sql
```

## Paso 3: Verificar que se creó todo

Ejecuta esta query:

```sql
SELECT 
  (SELECT COUNT(*) FROM users) as usuarios,
  (SELECT COUNT(*) FROM muscle_groups) as grupos_musculares,
  (SELECT COUNT(*) FROM routines) as rutinas,
  (SELECT COUNT(*) FROM exercises) as ejercicios;
```

Deberías ver:
```
usuarios | grupos_musculares | rutinas | ejercicios
---------|-------------------|---------|----------
   0     |        6          |    3    |    12
```

## Paso 4: Reinicia el servidor

```bash
npm run dev
```

El error de `CLIENT_FETCH_ERROR` debería desaparecer.

---

## Si Aún Tienes Error:

1. Verifica que la BD esté creada: `\l`
2. Verifica que las tablas existan: `\dt`
3. Verifica que puedas conectar desde Node.js:

```bash
node -e "
const { Pool } = require('pg');
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
pool.query('SELECT NOW()', (err, res) => {
  if (err) console.error('ERROR:', err.message);
  else console.log('✅ Conexión OK:', res.rows[0]);
  process.exit(0);
});
"
```

---

## Contenido del Script

El archivo `public/SETUP_VANTAFIT.sql` contiene:

✅ **Tablas**:
- users (para NextAuth)
- muscle_groups (6 grupos: pecho, espalda, bíceps, tríceps, hombro, pierna)
- routines (Push, Pull, Piernas)
- exercises (13 ejercicios predefinidos)
- routine_exercises (asociación)
- workout_sessions (sesiones de entrenamiento)
- sets (sets individuales)

✅ **Índices**: Para performance en queries

✅ **Functions (Stored Procedures)**:
- `sp_create_workout_session()` - Crear sesión
- `sp_save_set()` - Guardar set
- `sp_get_last_session()` - Última sesión
- `sp_get_exercise_progress()` - Progreso histórico
- `sp_get_weekly_volume_by_muscle()` - Volumen semanal

✅ **Seed Data**: 
- 6 grupos musculares
- 3 rutinas default
- 13 ejercicios default

---

**Una vez ejecutado**: ¡La BD está lista y el error desaparecerá! 🎉
