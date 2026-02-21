-- ================================================================================
-- VANTAFIT - Stored Procedures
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
