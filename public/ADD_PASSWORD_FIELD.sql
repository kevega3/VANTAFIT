-- Migración: Agregar campo password_hash a tabla users
-- Ejecutar SOLO UNA VEZ

-- Si la columna no existe, agregarla
ALTER TABLE users ADD COLUMN IF NOT EXISTS password_hash VARCHAR(255);

-- Verificar
SELECT column_name FROM information_schema.columns WHERE table_name = 'users' AND column_name = 'password_hash';
