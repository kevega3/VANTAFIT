# VantaFit - Workout Tracker

Una aplicación de seguimiento de entrenamientos con rutinas Push/Pull/Piernas construida con **Next.js 16**, **NextAuth**, **PostgreSQL** y **Recharts**.

## Stack Tecnológico

- **Framework**: Next.js 16 (App Router + Turbopack)
- **Lenguaje**: TypeScript
- **Autenticación**: NextAuth.js (Credentials)
- **Base de datos**: PostgreSQL (Neon)
- **ORM/Query**: node-postgres (pg)
- **UI**: Material UI (MUI) + Tailwind CSS
- **Gráficos**: Recharts
- **Estilos**: CSS Modules

## Configuración Rápida

### Instalación

```bash
npm install
```

### Variables de Entorno

Las variables están en `.env.local`:

```env
DATABASE_URL=postgresql://...
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=vantafit_dev_secret_change_in_production
```

### Inicializar Base de Datos

```bash
# Ejecuta los scripts en orden (usando psql o tu cliente PostgreSQL)
psql -U neondb_owner -h <host> -d neondb -f baseDatos/01_tables.sql
psql -U neondb_owner -h <host> -d neondb -f baseDatos/02_functions.sql
psql -U neondb_owner -h <host> -d neondb -f baseDatos/03_seed.sql
```

### Ejecutar

```bash
npm run dev
# Abre http://localhost:3000
```

## Credenciales de Prueba

Usa cualquier email y contraseña:
- **Email**: test@example.com
- **Contraseña**: cualquiera

Se crea automáticamente un usuario en la BD en el primer login.

## Estado del Proyecto

✅ **FASE 0-2 Completadas**
- Autenticación funcional con NextAuth
- Dashboard protegido
- Layout responsive con tema dark
- Base de datos lista con tablas y stored procedures

⏳ **FASE 3-6 En Desarrollo**
- Gestión de rutinas (cards)
- Formularios de entrenamiento
- Gráficos de progreso
- Optimización y deploy

## Estructura

```
/app/(dashboard)     - Rutas protegidas
  /dashboard         - Panel principal
  /rutina/[id]      - Sesión de entrenamiento
  /historial        - Histórico y gráficos
/lib
  /db.ts           - Pool de conexiones PostgreSQL
  /auth.ts         - Configuración NextAuth
/baseDatos          - Scripts SQL
/components         - Componentes React
```

## Scripts

- `npm run dev` - Desarrollo con hot reload
- `npm run build` - Build para producción
- `npm run start` - Ejecutar build de producción
- `npm run lint` - Validar código

## Rutas

| Ruta | Descripción | Protegida |
|------|-------------|-----------|
| `/` | Home | No |
| `/login` | Página de login | No |
| `/dashboard` | Panel principal | Sí |
| `/rutina/[id]` | Sesión de entrenamiento | Sí |
| `/historial` | Historial y gráficos | Sí |

## API

### Autenticación
- `GET /api/auth/session` - Obtener sesión actual
- `POST /api/auth/callback/credentials` - Login
- `GET /api/auth/signout` - Logout

---

**Stack Completo**: Next.js 16 + TypeScript + NextAuth + PostgreSQL + Recharts
