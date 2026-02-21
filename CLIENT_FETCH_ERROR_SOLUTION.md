# ⚠️ Error: CLIENT_FETCH_ERROR - SOLUCIÓN

## Error Reportado
```
[next-auth][error][CLIENT_FETCH_ERROR] 
"Failed to fetch"
```

## Causas Posibles (en orden de probabilidad)

1. ❌ **Base de datos no inicializada** (MÁS PROBABLE)
   - Las tablas no existen
   - Las funciones no están creadas
   
2. ❌ **Credenciales de BD incorrectas**
   - DATABASE_URL mal configurado
   - Contraseña inválida
   
3. ❌ **NEXTAUTH_SECRET no configurado o vacío**
   - Necesita un valor válido de al menos 32 caracteres
   
4. ❌ **Puerto 5432 bloqueado**
   - Firewall bloqueando conexión a PostgreSQL

## ✅ SOLUCIÓN PASO A PASO

### Paso 1: Ejecutar el Script SQL

Primero, **DEBES** crear la BD e inicializar todos los objetos:

```bash
# Opción A: Usar psql
psql -h ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech \
     -U neondb_owner \
     -d vantafit \
     -f public/SETUP_VANTAFIT.sql

# Luego ingresa contraseña: npg_MGB5mnPh9fOr
```

**O**

```bash
# Opción B: Usar pgcli
pgcli postgresql://neondb_owner:npg_MGB5mnPh9fOr@ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech/vantafit < public/SETUP_VANTAFIT.sql
```

**O**

```bash
# Opción C: Neon Web Console
# 1. https://console.neon.tech
# 2. SQL Editor
# 3. Copia todo de public/SETUP_VANTAFIT.sql
# 4. Pega y ejecuta
```

### Paso 2: Verificar que la BD está lista

```sql
-- Conecta a la BD y ejecuta:
SELECT COUNT(*) as total_tablas FROM information_schema.tables 
WHERE table_schema = 'public';

-- Deberías ver: 7 tablas
```

### Paso 3: Verificar .env.local

Asegúrate de que `.env.local` tenga:

```env
DATABASE_URL=postgresql://neondb_owner:npg_MGB5mnPh9fOr@ep-empty-firefly-ai909e4f-pooler.c-4.us-east-1.aws.neon.tech/vantafit?sslmode=require
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=vantafit_dev_secret_2026_very_long_secret_key_change_in_production_d8f5e9c3a1b7f2e4
```

**Importante**: 
- `vantafit` debe ser el nombre de la BD (no `neondb`)
- `NEXTAUTH_SECRET` debe tener al menos 32 caracteres

### Paso 4: Reiniciar el servidor

```bash
# Ctrl+C en la terminal donde corre npm run dev

# Limpia cache
rm -Force -Recurse .next

# Reinicia
npm run dev
```

### Paso 5: Verificar que funciona

1. Abre http://localhost:3000
2. Deberías ver la página de **Login** (no error)
3. Intenta hacer login con cualquier email/password
4. Si ve el dashboard = ✅ **FUNCIONA**

---

## 🔍 Si Aún Tienes Error:

### Verificar conexión a BD

En PowerShell:

```powershell
# Prueba que Node pueda conectar
npm install dotenv pg

node -e "
const { Pool } = require('pg');
require('dotenv').config();
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
pool.query('SELECT COUNT(*) FROM users', (err, res) => {
  if (err) console.error('❌ ERROR:', err.message);
  else console.log('✅ Conexión OK. Usuarios:', res.rows[0].count);
  process.exit(0);
});
"
```

### Verificar que las tablas existen

```sql
-- Ejecuta en Neon Console:
\dt

-- Deberías ver:
-- users
-- muscle_groups  
-- routines
-- exercises
-- routine_exercises
-- workout_sessions
-- sets
```

### Ver logs de NextAuth

En el navegador:

1. Abre DevTools (F12)
2. Console tab
3. Busca el error exacto
4. El error dirá si es BD o config

---

## 📋 Checklist Completo

- [ ] BD `vantafit` creada en Neon
- [ ] Script `public/SETUP_VANTAFIT.sql` ejecutado exitosamente
- [ ] 7 tablas creadas (verificadas en Neon Console)
- [ ] 5 functions creadas
- [ ] `.env.local` tiene `DATABASE_URL` con `vantafit`
- [ ] `NEXTAUTH_SECRET` tiene 32+ caracteres
- [ ] Server reiniciado
- [ ] Página login visible sin errores
- [ ] Puedes hacer login con cualquier email/password

---

## ✅ Una Vez Que Funcione

El error desaparecerá y verás:
- ✅ Página login renderizada
- ✅ Puedes crear cuenta
- ✅ Puedes hacer login
- ✅ Redirección a dashboard
- ✅ Sidebar con usuario info
- ✅ Botón logout funciona

**Luego podrás continuar con FASE 3!** 🚀
