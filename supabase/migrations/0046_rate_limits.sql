-- Rate limit windows for submit-prediction

CREATE TABLE IF NOT EXISTS public.prediction_rate_limits (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  window_start timestamptz NOT NULL DEFAULT now(),
  count integer NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id, window_start)
);

CREATE INDEX IF NOT EXISTS idx_rate_limits_user_window
  ON public.prediction_rate_limits (user_id, window_start DESC);

ALTER TABLE public.prediction_rate_limits ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS users_own_rate_limits ON public.prediction_rate_limits;

CREATE POLICY users_own_rate_limits
  ON public.prediction_rate_limits
  FOR ALL
  USING (auth.uid() = user_id);

CREATE OR REPLACE FUNCTION cleanup_expired_rate_limits()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  DELETE FROM public.prediction_rate_limits
  WHERE window_start < now() - interval '1 hour';
END;
$$;
