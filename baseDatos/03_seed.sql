-- ================================================================================
-- VANTAFIT - Seed Data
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
