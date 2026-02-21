-- ================================================================================
-- VANTAFIT - COMPLETE DATABASE SETUP SCRIPT
-- Ejecuta este script en tu BD PostgreSQL para inicializar todo
-- ================================================================================

-- ================================================================================
-- TABLES
-- ================================================================================

-- Users table (synced by NextAuth)
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255),
  password_hash VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Muscle groups table
CREATE TABLE IF NOT EXISTS muscle_groups (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL
);

-- Routines table (Push, Pull, Piernas)
CREATE TABLE IF NOT EXISTS routines (
  id SERIAL PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  is_default BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Exercises table
CREATE TABLE IF NOT EXISTS exercises (
  id SERIAL PRIMARY KEY,
  muscle_group_id INT REFERENCES muscle_groups(id) ON DELETE SET NULL,
  name VARCHAR(255) NOT NULL,
  is_default BOOLEAN DEFAULT FALSE,
  created_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Routine exercises (many-to-many)
CREATE TABLE IF NOT EXISTS routine_exercises (
  id SERIAL PRIMARY KEY,
  routine_id INT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  exercise_id INT NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
  order_index INT DEFAULT 0,
  UNIQUE(routine_id, exercise_id)
);

-- Workout sessions
CREATE TABLE IF NOT EXISTS workout_sessions (
  id SERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  routine_id INT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP
);

-- Sets (exercises performed)
CREATE TABLE IF NOT EXISTS sets (
  id SERIAL PRIMARY KEY,
  session_id INT NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
  exercise_id INT NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
  reps INT NOT NULL,
  weight DECIMAL(8, 2) NOT NULL,
  rpe INT CHECK (rpe >= 1 AND rpe <= 10),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indices for performance
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_routines_user_id ON routines(user_id);
CREATE INDEX IF NOT EXISTS idx_exercises_muscle_group ON exercises(muscle_group_id);
CREATE INDEX IF NOT EXISTS idx_routine_exercises_routine_id ON routine_exercises(routine_id);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_user_id ON workout_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_routine_id ON workout_sessions(routine_id);
CREATE INDEX IF NOT EXISTS idx_sets_session_id ON sets(session_id);
CREATE INDEX IF NOT EXISTS idx_sets_exercise_id ON sets(exercise_id);
CREATE INDEX IF NOT EXISTS idx_sets_created_at ON sets(created_at);

-- ================================================================================
-- STORED PROCEDURES / FUNCTIONS
-- ================================================================================

-- 1. Create workout session
CREATE OR REPLACE FUNCTION sp_create_workout_session(
  p_user_id UUID,
  p_routine_id INT
) RETURNS INT AS $$
DECLARE
  v_session_id INT;
BEGIN
  INSERT INTO workout_sessions (user_id, routine_id, date)
  VALUES (p_user_id, p_routine_id, CURRENT_DATE)
  RETURNING id INTO v_session_id;
  
  RETURN v_session_id;
END;
$$ LANGUAGE plpgsql;

-- 2. Save set
CREATE OR REPLACE FUNCTION sp_save_set(
  p_session_id INT,
  p_exercise_id INT,
  p_reps INT,
  p_weight DECIMAL,
  p_rpe INT,
  p_notes TEXT
) RETURNS INT AS $$
DECLARE
  v_set_id INT;
BEGIN
  INSERT INTO sets (session_id, exercise_id, reps, weight, rpe, notes)
  VALUES (p_session_id, p_exercise_id, p_reps, p_weight, p_rpe, p_notes)
  RETURNING id INTO v_set_id;
  
  RETURN v_set_id;
END;
$$ LANGUAGE plpgsql;

-- 3. Get last session for user and routine
CREATE OR REPLACE FUNCTION sp_get_last_session(
  p_user_id UUID,
  p_routine_id INT
) RETURNS TABLE(
  session_id INT,
  session_date DATE,
  exercise_id INT,
  exercise_name VARCHAR,
  max_weight DECIMAL,
  volume DECIMAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    ws.id,
    ws.date,
    e.id,
    e.name,
    MAX(s.weight) as max_weight,
    SUM(s.reps * s.weight) as volume
  FROM workout_sessions ws
  JOIN sets s ON ws.id = s.session_id
  JOIN exercises e ON s.exercise_id = e.id
  WHERE ws.user_id = p_user_id
    AND ws.routine_id = p_routine_id
  GROUP BY ws.id, ws.date, e.id, e.name
  ORDER BY ws.date DESC
  LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- 4. Get exercise progress (historical)
CREATE OR REPLACE FUNCTION sp_get_exercise_progress(
  p_user_id UUID,
  p_exercise_id INT
) RETURNS TABLE(
  session_date DATE,
  max_weight DECIMAL,
  volume DECIMAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    ws.date,
    MAX(s.weight) as max_weight,
    SUM(s.reps * s.weight) as volume
  FROM workout_sessions ws
  JOIN sets s ON ws.id = s.session_id
  WHERE ws.user_id = p_user_id
    AND s.exercise_id = p_exercise_id
  GROUP BY ws.date
  ORDER BY ws.date ASC;
END;
$$ LANGUAGE plpgsql;

-- 5. Get weekly volume by muscle group
CREATE OR REPLACE FUNCTION sp_get_weekly_volume_by_muscle(p_user_id UUID)
RETURNS TABLE(
  muscle_group_name VARCHAR,
  volume DECIMAL,
  week_start DATE
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    mg.name,
    SUM(s.reps * s.weight) as volume,
    DATE_TRUNC('week', ws.date)::DATE as week_start
  FROM workout_sessions ws
  JOIN sets s ON ws.id = s.session_id
  JOIN exercises e ON s.exercise_id = e.id
  JOIN muscle_groups mg ON e.muscle_group_id = mg.id
  WHERE ws.user_id = p_user_id
    AND ws.date >= CURRENT_DATE - INTERVAL '7 days'
  GROUP BY mg.name, DATE_TRUNC('week', ws.date)
  ORDER BY week_start DESC, mg.name;
END;
$$ LANGUAGE plpgsql;

-- ================================================================================
-- SEED DATA
-- ================================================================================

-- Insert muscle groups
INSERT INTO muscle_groups (name) VALUES
  ('Pecho'),
  ('Espalda'),
  ('Bíceps'),
  ('Tríceps'),
  ('Hombro'),
  ('Pierna')
ON CONFLICT DO NOTHING;

-- Insert default routines (these will be system routines, not linked to users initially)
INSERT INTO routines (name, is_default) VALUES
  ('Push', TRUE),
  ('Pull', TRUE),
  ('Piernas', TRUE)
ON CONFLICT DO NOTHING;

-- Insert default exercises for Push
INSERT INTO exercises (muscle_group_id, name, is_default) VALUES
  (1, 'Press banca', TRUE),
  (1, 'Press inclinado', TRUE),
  (4, 'Fondos', TRUE),
  (5, 'Elevaciones laterales', TRUE),
  (4, 'Extensión tríceps', TRUE)
ON CONFLICT DO NOTHING;

-- Insert default exercises for Pull
INSERT INTO exercises (muscle_group_id, name, is_default) VALUES
  (2, 'Dominadas', TRUE),
  (2, 'Remo barra', TRUE),
  (3, 'Curl bíceps', TRUE),
  (5, 'Face pull', TRUE)
ON CONFLICT DO NOTHING;

-- Insert default exercises for Piernas
INSERT INTO exercises (muscle_group_id, name, is_default) VALUES
  (6, 'Sentadilla', TRUE),
  (6, 'Prensa', TRUE),
  (6, 'Peso muerto', TRUE),
  (6, 'Curl femoral', TRUE),
  (6, 'Gemelos', TRUE)
ON CONFLICT DO NOTHING;

-- Link exercises to routines (Push routine)
INSERT INTO routine_exercises (routine_id, exercise_id, order_index)
SELECT r.id, e.id, ROW_NUMBER() OVER (ORDER BY e.id) - 1
FROM routines r
CROSS JOIN exercises e
WHERE r.name = 'Push'
  AND e.muscle_group_id IN (1, 4, 5)
  AND e.is_default = TRUE
ON CONFLICT DO NOTHING;

-- Link exercises to routines (Pull routine)
INSERT INTO routine_exercises (routine_id, exercise_id, order_index)
SELECT r.id, e.id, ROW_NUMBER() OVER (ORDER BY e.id) - 1
FROM routines r
CROSS JOIN exercises e
WHERE r.name = 'Pull'
  AND e.muscle_group_id IN (2, 3, 5)
  AND e.is_default = TRUE
  AND e.name != 'Elevaciones laterales'
ON CONFLICT DO NOTHING;

-- Link exercises to routines (Piernas routine)
INSERT INTO routine_exercises (routine_id, exercise_id, order_index)
SELECT r.id, e.id, ROW_NUMBER() OVER (ORDER BY e.id) - 1
FROM routines r
CROSS JOIN exercises e
WHERE r.name = 'Piernas'
  AND e.muscle_group_id = 6
  AND e.is_default = TRUE
ON CONFLICT DO NOTHING;

-- ================================================================================
-- Verificación
-- ================================================================================
SELECT 'Tablas creadas:' as status;
SELECT COUNT(*) as usuarios_count FROM users;
SELECT COUNT(*) as muscle_groups_count FROM muscle_groups;
SELECT COUNT(*) as routines_count FROM routines;
SELECT COUNT(*) as exercises_count FROM exercises;
SELECT COUNT(*) as routine_exercises_count FROM routine_exercises;

SELECT 'Setup completado exitosamente' as resultado;
